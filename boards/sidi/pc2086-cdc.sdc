# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
# PC2086 protocol-qualified CDC ONLY. No clock groups or blanket false paths.
# RPC: payload written with toggle, then held until opposite-domain reply.
# Two synchronizer flops + registered pending => earliest consumption >=2Td.
# Conservative max below one Td includes routing/logic and clock skew in TQ.
# Min0 is the standard asynchronous min-delay contract, not a phase assertion.
set cq_service [get_clocks {*|service_pll|auto_generated|pll1|clk[1]}]
set cq_video $video
proc pc2086_required {pattern} {
 set c [get_registers $pattern]
 if {[get_collection_size $c]==0} {error "Missing reviewed CDC register: $pattern"}
 return $c
}
# Slow levels sampled through two flops; only the first stage is asynchronous.
foreach item {
 {{*|manager|osd_enabled} {*|display|enable_meta}}
 {{*|manager|physical_tv} {*|tv_sync[0]}}
 {{release_pipe[2]} {*|display|reset_meta}}
} {
 set src [pc2086_required [lindex $item 0]]
 set dst [pc2086_required [lindex $item 1]]
 set_max_delay -from $src -to $dst 10.0
 set_min_delay -from $src -to $dst 0.0
}
set_max_delay -from $cq_video -to [pc2086_required {fault_sync[0]}] 10.0
set_min_delay -from $cq_video -to [pc2086_required {fault_sync[0]}] 0.0
# Only the first stages of the video clock request and acknowledgement.
foreach item {
 {{*|graphics|video|requested_low} {*|pixel_switch|request_sync[0]}}
 {{*|pixel_switch|applied_low} {*|pixel_switch|selected_sync[0]}}
 {{*|pixel_switch|enable_request} {*|pixel_switch|high_enable_sync[0]}}
 {{*|pixel_switch|enable_request} {*|pixel_switch|low_enable_sync[0]}}
} {
 set src [pc2086_required [lindex $item 0]]
 set dst [pc2086_required [lindex $item 1]]
 set_max_delay -from $src -to $dst 10.0
 set_min_delay -from $src -to $dst 0.0
}
# SPI first stages only; pointer bus delay limited below the fastest 20.833 ns period.
set cq_spi [get_clocks spi]
foreach pattern {{*|spi|rd_meta[*]} {*|spi|read_meta} {*|spi|write_meta}} {
 set dst [pc2086_required $pattern]
 set_max_delay -from $cq_service -to $dst 10.0
 set_min_delay -from $cq_service -to $dst 0.0
}
foreach pattern {{*|spi|wr_meta[*]} {*|spi|overflow_meta}} {
 set dst [pc2086_required $pattern]
 set_max_delay -from $cq_spi -to $dst 10.0
 set_min_delay -from $cq_spi -to $dst 0.0
}
# Snapshot taken only after synchronized host_read/write; bundle held until
# transfer frame ends. Inactive GET_SDSTAT payloads are not valid requests.
foreach pattern {{*|spi|request_lba[*]} {*|spi|request_unit[*]}} {
 set dst [pc2086_required $pattern]
 set_max_delay -from $cq_service -to $dst 25.0
 set_min_delay -from $cq_service -to $dst 0.0
}
# active_bank also selects cache port B. It is held across command 18h and the
# whole 512-byte writeback; the manager accepts no request before frame_end.
foreach pattern {{*|manager|active_bank} {*|manager|cache_lba[*]} {*|manager|cache_unit[*]}} {
 set src [get_registers $pattern]
 # active_bank is optimized away in the supported single-bank HD-off profile.
 if {[get_collection_size $src]==0 && $pattern eq "*|manager|active_bank"} {continue}
 if {[get_collection_size $src]==0} {error "Missing reviewed SPI held bundle: $pattern"}
 set_max_delay -from $src -to $cq_spi 25.0
 set_min_delay -from $src -to $cq_spi 0.0
}
proc pc2086_bundle {pattern dest budget} {
 set src [pc2086_required $pattern]
 set_max_delay -from $src -to $dest $budget
 set_min_delay -from $src -to $dest 0.0
}
set cq_service [get_clocks {*|service_pll|auto_generated|pll1|clk[1]}]
set cq_video $video
pc2086_bundle {*|cpu_link|request_payload[*]} $cq_video 25.0
pc2086_bundle {*|cpu_link|response_payload[*]} $cq_service 15.0
# One memory crossing with the held-payload protocol for both directions;
# each destination keeps its budget and its stage-0 toggle constraint.
pc2086_bundle {*|cache_memory|request_payload[*]} $cq_service 15.0
pc2086_bundle {*|cache_memory|response_payload[*]} $cq_video 25.0
# Only the metastability-absorbing first stage; second stage remains normally timed.
foreach instance {cpu_link cache_memory} {
 foreach pair {{request_toggle request_sync} {response_toggle response_sync}} {
  set src [pc2086_required "*|$instance|[lindex $pair 0]"]
  set dst [pc2086_required "*|$instance|[lindex $pair 1]\[0\]"]
  set_max_delay -from $src -to $dst 10.0
  set_min_delay -from $src -to $dst 0.0
 }
}
# Gray code: at most one source bit changes per increment. 10 ns is below the
# fastest pointer increment, 20.833 ns; skew is bounded as well.
set cq_rd [pc2086_required {*|spi|rd_gray[*]}]
set cq_wr [get_registers {*|spi|wr_gray[*] *|spi|wr_binary[5]}]
if {[get_collection_size $cq_wr]!=6} {error "Expected six registered Gray write bits"}
set_max_skew -from $cq_rd -to [pc2086_required {*|spi|rd_meta[*]}] 10.0
set_max_skew -from $cq_wr -to [pc2086_required {*|spi|wr_meta[*]}] 10.0
# Only asynchronous assertion pins of reviewed reset-release synchronizers.
# Their D-input stage-to-stage paths retain their ordinary destination clock.
# Reset assertion may happen at any phase; deassertion is locally synchronized.
set cq_release [pc2086_required {release_pipe[2]}]
# Two chains run on the service clock itself, the clock of release_pipe: the
# destination side of cache_memory and the source side of cpu_link. They keep
# the ordinary one-period recovery and removal checks. The fitter may merge
# these two, and those of the video clock, so either name can be missing.
set cq_reset_same [get_registers -nowarn {*|cache_memory|d_reset_pipe[*] *|cpu_link|s_reset_pipe[*]}]
set cq_same_count [get_collection_size $cq_reset_same]
if {$cq_same_count!=2 && $cq_same_count!=4} {error "Service-clock reset chains missing"}
set cq_reset [get_registers -nowarn {*|cache_memory|s_reset_pipe[*] *|cpu_link|d_reset_pipe[*] *|video_reset_pipe[*] *|sck_reset_pipe[*]}]
if {[get_collection_size $cq_reset]<4} {error "Reset-release chain inventory missing"}
set cq_reset_all [get_registers {*|s_reset_pipe[*] *|d_reset_pipe[*] *|video_reset_pipe[*] *|sck_reset_pipe[*]}]
if {[get_collection_size $cq_reset_all]!=[get_collection_size $cq_reset]+$cq_same_count} {error "Reset-release chain without a reviewed clock"}
set_max_delay -from $cq_release -to $cq_reset 10.0
set_min_delay -from $cq_release -to $cq_reset 0.0
# MiST firmware source 1dc61f55, spi_init/spi_fast/spi_fast_mmc: DLYBS=4 at
# MCK 48 MHz, at least 83.333 ns from select to the first SPCK. This bounds
# only select to the MISO output enable. The 37.516667 ns falling-edge MISO
# setup and the 24 MHz bit clock are not changed. The 2 ns CS input allowance
# is kept inside the 83.333 ns budget as a margin. Board firmware SD260409,
# whose hash matches the official publication. The CS qualifier budget keeps
# its value with the external maximum of 37.516667 ns taken as 0.
set_max_delay -from [get_ports {SPI_SS2 SPI_SS3 CONF_DATA0}] -to [get_ports SPI_DO] 45.816333

# The controller requests clock stop eight service cycles before
# changing the selector. The selector then remains stable for
# four more service clocks before the controller permits either bit to
# rise. Only this select-to-gate data cone gets a bounded delay.
set gate_src [pc2086_required {*|pixel_switch|select_low}]
set gate_dst [get_keepers {*|pixel_clock|*|clkctrl1~ena_reg}]
if {[get_collection_size $gate_dst]!=1} {error "Expected one physical pixel clock enable register"}
set_max_delay -from $gate_src -to $gate_dst 20.0
set_min_delay -from $gate_src -to $gate_dst 0.0
