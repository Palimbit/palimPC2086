# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
project_open pc2086
create_timing_netlist
read_sdc
set fd [open timing-summary.txt w]
set passed 1
set exception_ok 0
if {[info exists SPI_MISO_EXCEPTION_ID] && [info exists SPI_MISO_PIN_LIMIT_NS] && [info exists SAM7S_MISO_INFO_BUDGET_NS]} {
 if {$SPI_MISO_EXCEPTION_ID eq "pc2086-sam7s-miso-20261116" && $SPI_MISO_PIN_LIMIT_NS == 6.010 && $SAM7S_MISO_INFO_BUDGET_NS == 4.130 && [file exists spi-miso-exception.json]} {set exception_ok 1}
}
if {!$exception_ok} {set passed 0;puts $fd "FAIL accepted MISO exception missing or altered"}
set spi_fd [open spi-miso-corners.csv w]
puts $spi_fd "corner,condition,clock_pin_to_register_ns,register_to_pin_ns,pin_delay_ns,limit_ns,limit_margin_ns,SAM7S_info_margin_ns,setup_slack_ns,hold_slack_ns,IOE,direct_SCK,falling_launch,falling_capture"
set tx [get_registers {*|spi|tx_bit}]
set miso [get_ports SPI_DO]
if {[get_collection_size $tx]!=1 || [get_collection_size $miso]!=1} {error "MISO endpoints missing or ambiguous"}
set idx 0
foreach_in_collection op [get_available_operating_conditions] {
 set_operating_conditions $op
 update_timing_netlist
 puts $fd "CORNER $idx $op"
 foreach type {setup hold recovery removal} {
  set paths [get_timing_paths -$type -npaths 1]
  foreach_in_collection path $paths {
   set slack [get_path_info -slack $path]
   puts $fd "$type $slack"
   if {$slack<0} {set passed 0}
  }
  report_timing -$type -npaths 10 -detail full_path -file corner-$idx-$type.rpt
  foreach_in_collection path [get_timing_paths -$type -less_than_slack 0 -npaths 100000] {
   set from [get_node_info -name [get_path_info -from $path]]
   set to [get_node_info -name [get_path_info -to $path]]
   puts $fd "NEGATIVE $type [get_path_info -slack $path] $from -> $to"
   set passed 0
  }
 }
 report_min_pulse_width -file corner-$idx-pulse.rpt
 set pf [open corner-$idx-pulse.rpt r]
 set pulse [read $pf]
 close $pf
 if {![regexp {Worst case slack is (-?[0-9.]+)} $pulse all slack] || $slack<0} {set passed 0;puts $fd "FAIL pulse-width constraint"}
 report_max_skew -npaths 10 -detail full_path -file corner-$idx-max-skew.rpt
 set sf [open corner-$idx-max-skew.rpt r]
 set skew [read $sf]
 close $sf
 if {![regexp {Worst case slack is (-?[0-9.]+)} $skew all slack] || $slack<0} {set passed 0}
 # Measure the complete SCK-pin -> transmitting register -> MISO-pin path.
 # The launch phase is subtracted, but source clock insertion is NOT removed.
 set setup_paths [get_timing_paths -setup -from $tx -to $miso -npaths 1 -detail full_path]
 set hold_paths [get_timing_paths -hold -from $tx -to $miso -npaths 1 -detail full_path]
 if {[get_collection_size $setup_paths]!=1 || [get_collection_size $hold_paths]!=1} {error "MISO data path is not timed"}
 foreach_in_collection path $hold_paths {set spi_hold [get_path_info -slack $path]}
 foreach_in_collection path $setup_paths {
  set pin_delay [expr {[get_path_info -arrival_time $path]-[get_path_info -launch_time $path]}]
  set data_delay [get_path_info -data_delay $path]
  set clock_delay [expr {$pin_delay-$data_delay}]
  set spi_setup [get_path_info -slack $path]
  set falling_launch [get_path_info -from_clock_is_inverted $path]
  set falling_capture [get_path_info -to_clock_is_inverted $path]
  set ioe 0
  set direct 1
  set sck_seen 0
  set points_fd [open corner-$idx-spi-points.txt w]
  foreach_in_collection point [get_path_info -arrival_points $path] {
   set node [get_point_info -node $point]
   set loc [get_point_info -location $point]
   set name ""
   if {[catch {get_node_info -name $node} name]} {set name ""}
   puts $points_fd "$name;$loc;[get_point_info -type $point];[get_point_info -total_delay $point]"
   if {[string match {*tx_bit*} $name] && [string match {DDIOOUTCELL_*} $loc]} {set ioe 1}
   if {[string match {*CLKCTRL*} $loc] || [string match {*CLKCTRL*} $name] || [string match {*CLKENA*} $name]} {set direct 0}
   if {$name eq "SPI_SCK"} {set sck_seen 1}
  }
  close $points_fd
  set direct [expr {$direct && $sck_seen}]
  set margin [expr {6.010-$pin_delay}]
  set info_margin [expr {4.130-$pin_delay}]
  puts $spi_fd "$idx,$op,$clock_delay,$data_delay,$pin_delay,6.010,$margin,$info_margin,$spi_setup,$spi_hold,$ioe,$direct,$falling_launch,$falling_capture"
  puts $fd "SAM7S_INFO setup $info_margin clock $clock_delay data $data_delay total $pin_delay"
  if {$margin<0 || $spi_hold<0 || !$ioe || !$direct || !$falling_launch || !$falling_capture} {
   set passed 0
   puts $fd "FAIL MISO regression bound, hold, IOE or direct falling-edge clock"
  }
 }
 report_timing -setup -from $tx -to $miso -npaths 4 -detail full_path -file corner-$idx-spi-setup.rpt
 report_timing -hold -from $tx -to $miso -npaths 4 -detail full_path -file corner-$idx-spi-hold.rpt
 incr idx
}
report_clocks -file physical-clocks.rpt
report_clock_transfers -file physical-transfers.rpt
report_ucp -file physical-unconstrained.rpt
set uf [open physical-unconstrained.rpt r]
set ucp [read $uf]
close $uf
foreach line [split $ucp "\n"] {
 if {[regexp {; (Illegal Clocks|Unconstrained [^;]+) *; *([0-9]+) *; *([0-9]+) *;} $line all label setup hold]} {
  if {$setup!=0 || $hold!=0} {set passed 0}
 }
}
report_exceptions -file physical-exceptions.rpt
report_timing -setup -to [get_ports SPI_DO] -npaths 10 -detail full_path -file SPI-output-setup.rpt
report_timing -hold -to [get_ports SPI_DO] -npaths 10 -detail full_path -file SPI-output-hold.rpt
report_timing -setup -from [get_ports SPI_DI] -npaths 10 -detail full_path -file SPI-input-setup.rpt
report_timing -setup -from [get_ports {SDRAM_DQ[*]}] -npaths 10 -detail full_path -file SDRAM-input-setup.rpt
report_timing -hold -from [get_ports {SDRAM_DQ[*]}] -npaths 10 -detail full_path -file SDRAM-input-hold.rpt
report_timing -setup -to [get_ports {SDRAM_DQ[*] SDRAM_A[*]}] -npaths 10 -detail full_path -file SDRAM-output-setup.rpt
close $fd
close $spi_fd
if {$idx!=3 || [get_collection_size [get_clocks *]]!=9} {set passed 0}
set result [open timing-gate.txt w]
puts $result "TIMING_PASSED $passed"
puts $result "SPI_EXCEPTION_PRESENT $exception_ok"
puts $result "SAM7S_WORST_CASE_CLOSED 0"
puts $result "TRIAL_ELIGIBLE $passed"
close $result
delete_timing_netlist
project_close
if {!$passed} {error "Timing or accepted SPI regression gate failed; do not assemble/release"}
