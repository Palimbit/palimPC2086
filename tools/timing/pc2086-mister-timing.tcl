# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
# The raw reports include the inherited framework exceptions and uncovered
# interfaces. A pass applies only to paths covered by these constraints.
project_open PC2086
create_timing_netlist
read_sdc pc2086-complete.sdc
set fd [open timing-summary.txt w]
set passed 1
set index 0
proc pc2086_pulse_slack {filename} {
 set f [open $filename r]
 set report [read $f]
 close $f
 set column -1
 set minimum ""
 foreach line [split $report "\n"] {
  set cells {}
  foreach value [lrange [split $line {;}] 1 end-1] {lappend cells [string trim $value]}
  set header [lsearch -exact $cells Slack]
  if {$header>=0} {set column $header;continue}
  if {$column<0 || [llength $cells]<=$column} {continue}
  set value [lindex $cells $column]
  if {[string is double -strict $value] && ($minimum eq "" || $value<$minimum)} {set minimum $value}
 }
 return $minimum
}
foreach_in_collection op [get_available_operating_conditions] {
 set_operating_conditions $op
 update_timing_netlist
 puts $fd "CORNER $index $op"
 foreach type {setup hold recovery removal} {
  set paths [get_timing_paths -$type -npaths 1]
  if {[get_collection_size $paths]==0} {
   puts $fd "$type NO_PATH"
   if {$type eq "setup" || $type eq "hold"} {set passed 0}
  }
  foreach_in_collection path $paths {
   set slack [get_path_info -slack $path]
   puts $fd "$type $slack"
   if {$slack<0} {set passed 0}
  }
  report_timing -$type -npaths 20 -detail full_path -file corner-$index-$type.rpt
 }
 set pulse pulse-$index.rpt
 report_min_pulse_width -detail summary -nworst 10 -file $pulse
 set slack [pc2086_pulse_slack $pulse]
 puts $fd "pulse $slack"
 if {$slack eq "" || $slack<0} {set passed 0}
 if {[file exists pc2086-framework-cdc.sdc]} {
  set cdc_net "cdc-net-delay-$index.rpt"
  report_net_delay -file $cdc_net
  lassign [pc2086_framework_net_status $cdc_net] cdc_groups slack cdc_ok
  puts $fd "cdc-net-delay $slack groups $cdc_groups"
  if {!$cdc_ok} {set passed 0}
 }
 incr index
}
if {$index<4} {set passed 0}
report_clocks -file clocks.rpt
report_clock_transfers -file clock-transfers.rpt
report_ucp -file unconstrained.rpt
report_exceptions -file exceptions.rpt
report_sdc -file resolved-sdc.rpt
report_metastability -file metastability.rpt
foreach name {pc2086_efi pc2086_cpu pc2086_sdram_pin} {
 if {[get_collection_size [get_clocks $name]]!=1} {set passed 0}
}
set cpu [get_clocks pc2086_cpu]
set sdram [get_clocks pc2086_sdram_pin]
set service [get_clocks {*|pll|pll_inst|altera_pll_i|*[0].*|divclk}]
set capture [get_clocks {*|pll|pll_inst|altera_pll_i|*[2].*|divclk}]
set video_high [get_clocks {*|video_pll|pll_inst|altera_pll_i|*[0].*|divclk}]
set high_expected 35.310344828
set low_expected 39.724137931
if {[get_collection_size [get_clocks -nowarn pc2086_video_low]]==1} {
 set video_low [get_clocks pc2086_video_low]
 set vco [get_clocks {*|video_pll|pll_inst|altera_pll_i|*|fpll_0|fpll|vcoph[0]}]
 if {[get_collection_size $vco]!=1} {error "Missing PC2086 video VCO clock"}
 set vco_period [get_clock_info -period $vco]
 puts $fd "video-vco period $vco_period"
 # TimeQuest reports the VCO rounded to picoseconds; the divided clocks keep
 # the exact period (906.25 MHz / 32 and / 36).
 if {abs($vco_period-1.103448276)>0.0011} {set passed 0}
} else {
 set video_low [get_clocks {*|video_pll|pll_inst|altera_pll_i|*[1].*|divclk}]
}
foreach mode [list [list text $video_high $high_expected] [list graphics $video_low $low_expected]] {
 lassign $mode label clock expected
 set period [get_clock_info -period $clock]
 set paths [get_timing_paths -setup -from_clock $clock -to_clock $clock -npaths 1]
 puts $fd "video-$label period $period paths [get_collection_size $paths]"
 if {abs($period-$expected)>0.005 || [get_collection_size $paths]==0} {set passed 0}
}

foreach transfer [list [list cpu-service $cpu $service] [list service-cpu $service $cpu] \
                       [list sdram-capture $sdram $capture] [list capture-service $capture $service] \
                       [list service-sdram $service $sdram]] {
 lassign $transfer label from to
 set paths [get_timing_paths -setup -from_clock $from -to_clock $to -npaths 1]
 if {[get_collection_size $paths]==0} {puts $fd "$label NO_PATH";set passed 0}
 report_timing -setup -from_clock $from -to_clock $to -npaths 5 -detail full_path -file $label.rpt
}
foreach type {setup hold} {
 report_timing -$type -from [get_ports {SDRAM_DQ[*]}] -npaths 10 -detail full_path -file sdram-input-$type.rpt
 report_timing -$type -to [get_ports {SDRAM_DQ[*] SDRAM_A[*]}] -npaths 10 -detail full_path -file sdram-output-$type.rpt
}
close $fd
set fd [open timing-gate.txt w]
puts $fd "TIMING_PASSED $passed"
close $fd
delete_timing_netlist
project_close -dont_export_assignments
if {!$passed} {error "Timing gate failed; RBF assembly must wait"}
