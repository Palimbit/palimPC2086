# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
# Additional CDC constraints for the versioned PC2086 framework adaptations.
# The native RPC and SDRAM constraints remain in pc2086-mister.sdc.
# Every pair below is a direct register-to-register wire between clocks
# with no defined phase: the native video PLL, the service PLL and the
# framework clocks. A set_max_delay between such clocks is not a data path
# bound in this Quartus edition: the analyzer adds the difference of the
# two clock insertion delays, about 6 to 7 ns between the video and the
# service PLL because only the service PLL compensates its network, and
# leaves about 1 ns of an 8 ns budget to the wire. That difference has no
# meaning for a toggle or a held payload. set_data_delay, which would
# exclude it, is not supported by the Lite analyzer, and set_max_skew is
# dropped together with any false path. So the relational check is cut and
# the bound is the routed wire itself: set_net_delay, which still applies
# under a false path or clock group, and which the timing gate requires on
# all 30 groups (pc2086_framework_net_status). With no logic on these wires
# the cell delays add well under 1.5 ns to it.
proc pc2086_framework_bound {from to budget} {
 set src [pc2086_regs $from]
 set dst [pc2086_regs $to]
 # The destination here is exactly the first of two synchronizer flops.
 # An unrelated source edge has no defined setup or hold time at this
 # first-stage input; the wire keeps its net limit and the second stage
 # remains timed in its own clock.
 set_false_path -from $src -to $dst
 set_net_delay -from $src -to $dst -max $budget
}
# A bundled snapshot is captured on the third destination edge after
# the request reaches the first synchronizer. The sender holds it until
# the acknowledged copy has crossed two source flops. So a payload wire
# needs only to settle within two destination periods of the request
# wire: at least 13.464 ns at 148.5 MHz, the fastest destination here,
# against at most the net budget plus the cell delays of the two flops.
proc pc2086_held_payload_bound {from to budget} {
 set src [pc2086_regs $from]
 set dst [pc2086_regs $to]
 set_false_path -from $src -to $dst
 set_net_delay -from $src -to $dst -max $budget
}
foreach instance {
 telemetry_video telemetry_reference aspect_bounds_cdc
 ascal_input_mode_cdc ascal_output_mode_cdc analog_cfg_cdc
 subcarrier_allow_cdc osd_control
} {
 pc2086_framework_bound "*$instance|request" "*$instance|request_sync\[0\]" 8.0
 pc2086_framework_bound "*$instance|acknowledge" "*$instance|ack_sync\[0\]" 8.0
 if {$instance ne "osd_control"} {
  set budget [expr {$instance in {"analog_cfg_cdc" "ascal_input_mode_cdc"} ? 10.0 : 8.0}]
  pc2086_held_payload_bound "*$instance|payload*" "*$instance|dst_data*" $budget
 }
}
# The VGA OSD clock may follow native video or the analyzed HDMI clock.
# At 148.5 MHz two destination periods are at least 13.464 ns.
# The separately clocked HDMI OSD keeps an 8 ns payload bound.
foreach {osd budget} {vga_osd 10.0 hdmi_osd 8.0} {
 pc2086_held_payload_bound "*$osd|*osd_control|payload*" "*$osd|*osd_control|dst_data*" $budget
}
foreach {src dst} {
 frame_vs_src {frame_vs_sync[0]}
 cfg_done {cfg_done_video_sync[0]}
 cfg_done {cfg_done_hdmi_sync[0]}
 lowlat {lowlat_pll_sync[0]}
 hdmi_out_vs {hdmi_tx_vs_sync[0]}
} {
 pc2086_framework_bound $src $dst 8.0
}
pc2086_bound $video [pc2086_regs {*|core_fault_sync[0]}] 15.0


proc pc2086_framework_net_status {filename} {
 set f [open $filename r]
 set count 0
 set worst ""
 set valid 1
 while {[gets $f line]>=0} {
  if {![regexp {^\s*;\s*set_net_delay\s*;\s*([^;]+)\s*;} $line -> raw]} {continue}
  incr count
  set slack [string trim $raw]
  if {![string is double -strict $slack]} {set valid 0; continue}
  if {$worst eq "" || $slack<$worst} {set worst $slack}
 }
 close $f
 return [list $count $worst [expr {$valid && $count==30 && $worst ne "" && $worst>=0.0}]]
}
