# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
# PC2086 constraints, read after the MiSTer framework SDC. The related clocks
# of the core stay timed. The SPI and external VGA pin timing of the SiDi do
# not apply on this board.
proc pc2086_collection {collection count description} {
 if {[get_collection_size $collection]!=$count} {error "Expected $count PC2086 $description"}
 return $collection
}
proc pc2086_regs {pattern} {
 set nodes [get_registers $pattern]
 if {[get_collection_size $nodes]==0} {error "Missing PC2086 reviewed register: $pattern"}
 return $nodes
}
set service_pattern {*|pll|pll_inst|altera_pll_i|*[0].*|divclk}
set forward_pattern {*|pll|pll_inst|altera_pll_i|*[1].*|divclk}
set capture_pattern {*|pll|pll_inst|altera_pll_i|*[2].*|divclk}
set high_pattern {*|video_pll|pll_inst|altera_pll_i|*[0].*|divclk}
set low_pattern {*|video_pll|pll_inst|altera_pll_i|*[1].*|divclk}
set service [pc2086_collection [get_clocks $service_pattern] 1 {48 MHz service clock}]
set capture [pc2086_collection [get_clocks $capture_pattern] 1 {48 MHz SDRAM capture clock}]
set video_high [pc2086_collection [get_clocks $high_pattern] 1 {high video clock}]
if {$pc2086_dynamic_video} {
 # Reconfiguration keeps one legal PLL output at the framework's clock
 # selector. Model both frequencies as alternative clocks on this pin.
 set video_pin [pc2086_collection [get_pins -compatibility_mode $high_pattern] 1 {video clock pin}]
 set video_phase [pc2086_collection [get_pins -compatibility_mode {*|video_pll|pll_inst|altera_pll_i|*|counter[0].output_counter|vco0ph[0]}] 1 {video counter VCO phase pin}]
 set video_vco [pc2086_collection [get_clocks {*|video_pll|pll_inst|altera_pll_i|*|fpll_0|fpll|vcoph[0]}] 1 {video VCO clock}]
 foreach_in_collection clock $video_vco {set video_master [get_clock_info -name $clock]}
 create_generated_clock -name pc2086_video_low -source $video_phase \
    -master_clock $video_master -divide_by 36 -duty_cycle 50 -add $video_pin
 set video_low [pc2086_collection [get_clocks pc2086_video_low] 1 {low video clock}]
} else {
 set video_low [pc2086_collection [get_clocks $low_pattern] 1 {low video clock}]
}
set video [add_to_collection $video_high $video_low]
set service_pin [pc2086_collection [get_pins -compatibility_mode $service_pattern] 1 {service clock pin}]
set forwarded [pc2086_collection [get_pins -compatibility_mode $forward_pattern] 1 {forwarded SDRAM clock pin}]
set efi [pc2086_collection [get_registers {*|service|machine|system_core|motherboard|efi}] 1 {EFI register}]
set cpu_clk [pc2086_collection [get_registers {*|service|machine|system_core|motherboard|processor|frontend|clock_generator|cpu_clk}] 1 {CPU clock register}]
create_generated_clock -name pc2086_efi -source $service_pin -divide_by 2 $efi
create_generated_clock -name pc2086_cpu -source $efi -edges {1 3 7} $cpu_clk
create_generated_clock -name pc2086_sdram_pin -source $forwarded -divide_by 1 [get_ports SDRAM_CLK]
# Only one PLL output reaches CLK_VIDEO. Keep the source and destination
# service/video clocks related for all native paths except the reviewed RPCs.
set_clock_groups -exclusive -group $video_high -group $video_low
# Extend the framework's independent domain policy to the second native PLL.
set framework_other [get_clocks {
 pll_hdmi|pll_hdmi_inst|altera_pll_i|*[0].*|divclk
 pll_audio|pll_audio_inst|altera_pll_i|*[0].*|divclk
 spi_sck hdmi_sck *|h2f_user0_clk FPGA_CLK1_50 FPGA_CLK2_50 FPGA_CLK3_50
}]
set_clock_groups -exclusive -group $video -group $framework_other

# Standard SDRAM module, chip 0 only, CAS latency 2: the external budget at
# the SDRAM pins.
set_input_delay -clock pc2086_sdram_pin -max 6.6 [get_ports {SDRAM_DQ[*]}]
set_input_delay -clock pc2086_sdram_pin -min 1.8 [get_ports {SDRAM_DQ[*]}]
set_output_delay -clock pc2086_sdram_pin -max 2.0 [get_ports {SDRAM_A[*] SDRAM_BA[*] SDRAM_nCS SDRAM_nRAS SDRAM_nCAS SDRAM_nWE SDRAM_CKE SDRAM_DQML SDRAM_DQMH SDRAM_DQ[*]}]
set_output_delay -clock pc2086_sdram_pin -min -1.3 [get_ports {SDRAM_A[*] SDRAM_BA[*] SDRAM_nCS SDRAM_nRAS SDRAM_nCAS SDRAM_nWE SDRAM_CKE SDRAM_DQML SDRAM_DQMH SDRAM_DQ[*]}]

proc pc2086_bound {src dst budget} {
 set_max_delay -from $src -to $dst $budget
 set_min_delay -from $src -to $dst 0.0
}
# The service and video clocks come from two PLLs fed by FPGA_CLK2_50 with
# no defined phase between them. The analyzer still adds the difference of
# their insertion delays to these exceptions: about 6 to 7 ns, because only
# the service PLL compensates its network. Against a set_min_delay of zero
# that becomes a hold requirement of several ns on wires that carry no
# same-edge relationship at all.
# pc2086_cdc_rpc changes a payload only on the edge that flips its toggle
# and keeps it until the opposite side has seen the toggle through two
# flops and answered (rtl/pc2086_cdc_rpc.sv), so no capture can see it
# change: setup keeps its budget, hold is not a requirement. The toggle
# feeds only the first synchronizer flop, whose input has no hold time
# defined against an unrelated edge; the second stage remains timed.
proc pc2086_held_bound {src dst budget} {
 set_max_delay -from $src -to $dst $budget
 set_false_path -hold -from $src -to $dst
}
# Native video RPC payloads are held until the opposite-domain response.
# Retain the SiDi budgets; second-stage toggle synchronization remains timed.
pc2086_held_bound [pc2086_regs {*|cpu_link|request_payload[*]}] $video 25.0
pc2086_held_bound [pc2086_regs {*|cpu_link|response_payload[*]}] $service 15.0
foreach instance {cpu_link} {
 foreach pair {{request_toggle request_sync} {response_toggle response_sync}} {
  pc2086_held_bound [pc2086_regs "*|$instance|[lindex $pair 0]"] \
    [pc2086_regs "*|$instance|[lindex $pair 1]\[0\]"] 10.0
 }
}
if {$pc2086_dynamic_video} {
 # The video clock switch: single levels and toggles, each into the first of
 # two synchronizer flops. A zero minimum here makes the fitter lengthen the
 # wire by the clock insertion difference until it no longer meets the
 # maximum, so the hold side is cut as for the toggles above.
 pc2086_held_bound [pc2086_regs {*|graphics|video|requested_low}] \
    [pc2086_regs {*|pixel_switch|request_sync[0]}] 10.0
 pc2086_held_bound $service [pc2086_regs {*|pixel_switch|selected_sync[0] *|pixel_switch|ready_sync[0]}] 10.0
 pc2086_held_bound [pc2086_regs {*|pixel_switch|blank_req}] [pc2086_regs {*|pixel_switch|blank_req_sync[0]}] 10.0
 pc2086_held_bound [pc2086_regs {*|pixel_switch|blank_ack}] [pc2086_regs {*|pixel_switch|blank_ack_sync[0]}] 10.0
 # PLL lock is asynchronous to the service state machine. The second
 # synchronizer stage and every management/handshake path remain timed.
 set_false_path -to [pc2086_regs {*|pixel_switch|locked_sync[0]}]
} else {
 foreach item {
  {{*|graphics|video|requested_low} {*|pixel_switch|request_sync[0]}}
  {{*|pixel_switch|applied_low} {*|pixel_switch|selected_sync[0]}}
  {{*|pixel_switch|enable_request} {*|pixel_switch|high_enable_sync[0]}}
  {{*|pixel_switch|enable_request} {*|pixel_switch|low_enable_sync[0]}}
 } {
  pc2086_bound [pc2086_regs [lindex $item 0]] [pc2086_regs [lindex $item 1]] 10.0
 }
}
foreach name {{*|reset_sync[0]} {*|focus_sync[0]}} {
 set_false_path -to [pc2086_regs $name]
}
# PLL lock asserts reset asynchronously; release is synchronized to service.
set lock [pc2086_collection [get_pins -compatibility_mode {*|pll|pll_inst|altera_pll_i|*|lock}] 1 {service PLL lock pin}]
if {!$pc2086_dynamic_video} {
 set video_lock [pc2086_collection [get_pins -compatibility_mode {*|video_pll|pll_inst|altera_pll_i|*|lock}] 1 {video PLL lock pin}]
 set lock [add_to_collection $lock $video_lock]
}
set release [pc2086_collection [get_registers {*|release_pipe[*]}] 3 {service reset release registers}]
set_false_path -from $lock -to $release
# Two chains run on the service clock itself, the clock of release_pipe: the
# source side of cpu_link and the destination side of cache_memory. They keep
# the ordinary one-period recovery and removal checks. The fitter may merge
# the two, so either name can be missing.
set same_reset [get_registers -nowarn {*|cpu_link|s_reset_pipe[*] *|cache_memory|d_reset_pipe[*]}]
set same_count [get_collection_size $same_reset]
if {$same_count!=2 && $same_count!=4} {error "PC2086 service-clock reset chains missing"}
set other_reset [pc2086_regs {*|cpu_link|d_reset_pipe[*] *|cache_memory|s_reset_pipe[*] *|video_reset_pipe[*]}]
set every_reset [pc2086_regs {*|s_reset_pipe[*] *|d_reset_pipe[*] *|video_reset_pipe[*]}]
if {[get_collection_size $every_reset]!=[get_collection_size $other_reset]+$same_count} {error "PC2086 reset chain without a reviewed clock"}
pc2086_bound [pc2086_regs {*|release_pipe[2]}] $other_reset 10.0
pc2086_bound [pc2086_regs {*|release_pipe[2]}] [pc2086_regs {*|fallback_reset_sync[0]}] 10.0

# Sound Blaster DSP microcontroller (pc2086_mister_sound_blaster). sb_card_mcu
# advances JT8051, its internal RAM, the MOVX read register and the program
# memory read only on its 12 MHz enable, every fourth clock of the 48 MHz
# service clock.
# The bus side, the mailboxes and the image load stay single-cycle.
set sb_dsp {*|pc2086_mister_sound_blaster:blaster|sb_card_mcu:dsp|}
set sb_mcu [get_registers -nowarn [list "${sb_dsp}jt8051:cpu|*" "${sb_dsp}sb_mcu_iram:memory|storage*" "${sb_dsp}sb_mcu_iram:memory|q*" "${sb_dsp}xread_q*"]]
set sb_rom [get_registers -nowarn {*|pc2086_mister_sound_blaster:blaster|sb_firmware_store:firmware|altsyncram:*}]
if {[get_collection_size $sb_mcu]==0 || [get_collection_size $sb_rom]==0} {error "Sound Blaster DSP registers missing"}
set_multicycle_path -setup -from $sb_mcu -to $sb_mcu 4
set_multicycle_path -hold -from $sb_mcu -to $sb_mcu 3
set_multicycle_path -setup -from $sb_mcu -to $sb_rom 4
set_multicycle_path -hold -from $sb_mcu -to $sb_rom 3
set_multicycle_path -setup -from $sb_rom -to $sb_mcu 4
set_multicycle_path -hold -from $sb_rom -to $sb_mcu 3
derive_clock_uncertainty
