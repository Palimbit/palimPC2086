# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
# Inspect both native pixel modes without relying on routed delay annotation.
project_open PC2086
create_timing_netlist -post_map
read_sdc pc2086-complete.sdc
update_timing_netlist
set service [get_clocks {*|pll|pll_inst|altera_pll_i|*[0].*|divclk}]
set high [get_clocks {*|video_pll|pll_inst|altera_pll_i|*[0].*|divclk}]
set low [get_clocks pc2086_video_low]
set video [add_to_collection $high $low]
# Pre-map delay models do not include routing. Only these independently
# bounded zero-minimum hold paths may rely on the fitter adding delay.
proc pc2086_reviewed_preroute_hold {path} {
 if {[get_path_info -clock_relationship $path]!=0.0} {return 0}
 set from [get_node_info -name [get_path_info -from $path]]
 set to [get_node_info -name [get_path_info -to $path]]
 if {[regexp {:cpu_link\|request_payload\[} $from] && [regexp {:graphics\|} $to]} {return 1}
 if {[regexp {^(.*pc2086_mister_cdc_snapshot:[^|]+)\|([^[]+)} $from -> snapshot signal]} {
  switch -exact -- $signal {
   payload {return [string match "$snapshot|dst_data*" $to]}
   request {return [string equal "$snapshot|request_sync\[0\]" $to]}
   acknowledge {return [string equal "$snapshot|ack_sync\[0\]" $to]}
  }
 }
 foreach {src dst} {
  cfg_done {cfg_done_video_sync[0]}
  {:cpu_link|request_toggle} {:cpu_link|request_sync[0]}
  {:pixel_switch|ready_service} {:pixel_switch|ready_sync[0]}
  {:pixel_switch|blank_req} {:pixel_switch|blank_req_sync[0]}
  {:pixel_switch|applied_low} {:pixel_switch|selected_sync[0]}
 } {
  if {[string equal $src [string range $from end-[expr {[string length $src]-1}] end]] &&
      [string equal $dst [string range $to end-[expr {[string length $dst]-1}] end]]} {return 1}
 }
 return 0
}

set report [open cdc-postmap-summary.txt w]
set failed 0
foreach type {setup hold recovery removal} {
 foreach transfer [list [list service-video $service $video] [list video-service $video $service]] {
  lassign $transfer name source destination
  set bad [get_timing_paths -$type -from_clock $source -to_clock $destination -less_than_slack 0.0 -npaths 0 -pairs_only]
  set routed_hold 0
  set unexpected 0
  foreach_in_collection path $bad {
   if {$type eq "hold" && [pc2086_reviewed_preroute_hold $path]} {incr routed_hold} else {incr unexpected}
  }
  puts $report "$name $type unexpected $unexpected routed_hold_pending $routed_hold"
  report_timing -$type -from_clock $source -to_clock $destination -npaths 100 -detail summary -file cdc-postmap-$name-$type.rpt
  if {$unexpected>0} {set failed 1}
 }
}
report_net_delay -file cdc-postmap-net-delay.rpt
lassign [pc2086_framework_net_status cdc-postmap-net-delay.rpt] groups worst nets_ok
puts $report "net_delay_groups $groups worst $worst"
if {!$nets_ok} {set failed 1}
report_exceptions -file cdc-postmap-exceptions.rpt
report_clocks -file cdc-postmap-clocks.rpt
close $report
delete_timing_netlist
project_close -dont_export_assignments
if {$failed} {error "Negative estimated native service/video path remains"}
