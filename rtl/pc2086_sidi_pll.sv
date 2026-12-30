// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// Separate PLLs for SDRAM/service and the two VGA dot clocks.
module pc2086_sidi_pll(input wire clock_27,reset,request_low,output wire service,forwarded,video,locked,video_locked,selected_low);
 /* verilator lint_off UNUSEDSIGNAL */ wire [4:0] a,b; /* verilator lint_on UNUSEDSIGNAL */ // each PLL has five outputs and two are used
 altpll #(.inclk0_input_frequency(37037),.intended_device_family("Cyclone IV E"),.operation_mode("NORMAL"),.compensate_clock("CLK1"),.pll_type("AUTO"),
  .clk0_multiply_by(16),.clk0_divide_by(9),.clk0_duty_cycle(50),.clk0_phase_shift("10706"),.clk1_multiply_by(16),.clk1_divide_by(9),.clk1_duty_cycle(50),.clk1_phase_shift("0"),
  .port_inclk0("PORT_USED"),.port_clk0("PORT_USED"),.port_clk1("PORT_USED"),.port_locked("PORT_USED"),.width_clock(5)) service_pll(
  .inclk({1'b0,clock_27}),.areset(1'b0),.clkena(6'b111111),.extclkena(4'b1111),.fbin(1'b1),.clkswitch(1'b0),.scanclk(1'b0),.scanaclr(1'b0),.scanclkena(1'b0),.scanread(1'b0),.scanwrite(1'b0),.scandata(1'b0),.phasecounterselect(4'b0),.phaseupdown(1'b0),.phasestep(1'b0),.configupdate(1'b0),.pllena(1'b1),.pfdena(1'b1),.clk(a),.locked(locked));
 altpll #(.inclk0_input_frequency(37037),.intended_device_family("Cyclone IV E"),.operation_mode("NORMAL"),.compensate_clock("CLK0"),.pll_type("AUTO"),
  .clk0_multiply_by(21),.clk0_divide_by(20),.clk0_duty_cycle(50),.clk1_multiply_by(14),.clk1_divide_by(15),.clk1_duty_cycle(50),.port_clk1("PORT_USED"),.clk0_phase_shift("0"),.port_inclk0("PORT_USED"),.port_clk0("PORT_USED"),.port_locked("PORT_USED"),.width_clock(5)) video_pll(
  .inclk({1'b0,clock_27}),.areset(1'b0),.clkena(6'b111111),.extclkena(4'b1111),.fbin(1'b1),.clkswitch(1'b0),.scanclk(1'b0),.scanaclr(1'b0),.scanclkena(1'b0),.scanread(1'b0),.scanwrite(1'b0),.scandata(1'b0),.phasecounterselect(4'b0),.phaseupdown(1'b0),.phasestep(1'b0),.configupdate(1'b0),.pllena(1'b1),.pfdena(1'b1),.clk(b),.locked(video_locked));
 assign service=a[1];assign forwarded=a[0];
 wire select_low,clock_enable;
 pc2086_sidi_video_switch pixel_switch(.service(service),.video(video),.high_clock(b[0]),.low_clock(b[1]),.reset(reset),
  .request_low(request_low),.select_low(select_low),.clock_enable(clock_enable),.selected_low(selected_low));
 // The two PLL outputs occupy dynamic global mux inputs 2 and 3.
 // The dedicated falling-edge enable is held low across the selection change.
 altclkctrl #(.clock_type("Global Clock"),.intended_device_family("Cyclone IV E"),
  .ena_register_mode("falling edge")) pixel_clock(
  .inclk({b[1:0],2'b00}),.clkselect({1'b1,select_low}),.ena(clock_enable),.outclk(video));
endmodule

module pc2086_sidi_video_switch(
 input wire service,video,high_clock,low_clock,reset,request_low,
 output reg select_low=0,output wire clock_enable,selected_low
);
 (* altera_attribute="-name SYNCHRONIZER_IDENTIFICATION FORCED_IF_ASYNCHRONOUS" *)
 reg [1:0] request_sync=0, selected_sync=0;
 (* altera_attribute="-name SYNCHRONIZER_IDENTIFICATION FORCED_IF_ASYNCHRONOUS" *)
 reg [1:0] high_enable_sync=2'b11,low_enable_sync=2'b11;
 reg enable_request=1;
 always @(posedge high_clock)high_enable_sync<={high_enable_sync[0],enable_request};
 always @(posedge low_clock)low_enable_sync<={low_enable_sync[0],enable_request};
 assign clock_enable=select_low?low_enable_sync[1]:high_enable_sync[1];
 reg applied_low=0;
 reg [2:0] wait_ticks=0;
 localparam RUN=0, STOPPED=1, SETTLE=2;
 reg [1:0] state=RUN;
 assign selected_low=selected_sync[1];
 always @(posedge video)selected_sync<={selected_sync[0],applied_low};
 always @(posedge service)begin
  if(reset)begin
   request_sync<=0;applied_low<=0;wait_ticks<=0;state<=RUN;
   select_low<=0;enable_request<=1;
  end else begin
   request_sync<={request_sync[0],request_low};
   case(state)
    RUN:if(request_sync[1]!=applied_low)begin
     // Eight service periods cover two destination synchronizer
     // edges and the falling-edge gate even at the slower dot rate.
     enable_request<=0;wait_ticks<=7;state<=STOPPED;
    end
    STOPPED:if(wait_ticks!=0)wait_ticks<=wait_ticks-1'b1;
    else begin select_low<=request_sync[1];wait_ticks<=3;state<=SETTLE;end
    SETTLE:if(wait_ticks!=0)wait_ticks<=wait_ticks-1'b1;
    else begin applied_low<=select_low;enable_request<=1;state<=RUN;end
    default:state<=RUN;
   endcase
  end
 end
endmodule
