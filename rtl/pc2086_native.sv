// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
`include "pc2086_board.svh"
// The PC2086 motherboard: the 8086 and its bus interface, DMA, the router of
// CPU and DMA cycles to memory, I/O and graphics, the memory front end and the
// I/O devices. A functional model, not the timing of the ASIC. The CPU starts
// from RESET. The board header sets PC2086_NDP_SOCKET to build the 8087
// socket; ndp_fitted says whether an 8087 is in it. An empty socket leaves
// the bus exactly as a machine without one.
module pc2086_native #(parameter integer MEDIA_TIMEOUT_CLOCKS=262144, parameter bit DUMMY_PORTS=0,parameter bit HD_ENABLED=0,parameter bit ADLIB_ENABLED=0,parameter bit EMS_ENABLED=0,parameter integer CACHE_INDEX_BITS=9,parameter bit CACHE_WRITE_ALLOCATE=0,
 // Expansion slot with its own I/O decode (EXPANSION_BUS): expansion_route
 // marks the ports of the I/O address that the cards in it answer.
 parameter bit EXPANSION_BUS=0,parameter bit BOARD_TIME=0)(
 input wire adlib_enabled,ems_enabled,disk_fast,expansion_route,
 /* verilator lint_off UNUSEDSIGNAL */ input wire ndp_fitted, /* verilator lint_on UNUSEDSIGNAL */
 input wire [2:0] diagnostic_links,
 input wire clk,reset,warm_reset,run_enable,input wire hd_rom_ready,
 output wire device_cycle_complete,
 input wire [7:0] irq_external,input wire nmi_external,test_busy,io_check,
 input wire keyboard_clock,keyboard_data,output wire keyboard_clock_release,keyboard_data_release,
 input wire mouse_x_step,mouse_x_positive,mouse_y_step,mouse_y_positive,
 input wire uart_sin,uart_cts_n,uart_dsr_n,uart_ri_n,uart_dcd_n,
 output wire uart_sout,uart_dtr_n,uart_rts_n,uart_out1_n,uart_out2_n,
 input wire [7:0] parallel_data_in,input wire parallel_busy,parallel_ack_n,parallel_paper_out,parallel_selected,parallel_error_n,
 output wire [7:0] parallel_data_out,output wire parallel_data_oe,parallel_strobe_n,parallel_autofeed_n,parallel_init_n,parallel_select_n,
 input wire [3:0] dma_dreq,input wire dma_eop_n,
 output wire dev_valid,input wire dev_ready,output wire dev_write,output wire [1:0] dev_channel,output wire [7:0] dev_wdata,
 input wire dev_rsp_valid,output wire dev_rsp_ready,input wire [7:0] dev_rdata,input wire dev_error,
 input wire fdc_a_present,fdc_a_protected,fdc_b_present,fdc_b_protected,
 // 1: no floppy drive B on the cable (a one-drive model). Drive A is always fitted.
 input wire fdc_b_missing,
 // Settings file of the clock chip, unit 3 of the disk port: load is the pulse
 // of a mount and comes with a warm reset, which lasts until the file is read.
 input wire settings_load,settings_present,
 output wire settings_valid,input wire settings_ready,output wire settings_write,output wire [8:0] settings_offset,
 output wire [7:0] settings_wdata,input wire settings_rsp_valid,
 // Time of the board for the clock chip (BOARD_TIME), see palim_battery_rtc.
 input wire time_valid,output wire time_ready,input wire [2:0] time_index,input wire [7:0] time_data,output wire time_done,
 output wire fdc_media_valid,input wire fdc_media_ready,output wire fdc_media_write,
 output wire [1:0] fdc_media_unit,output wire [10:0] fdc_media_lba,output wire [8:0] fdc_media_offset,
 output wire [7:0] fdc_media_wdata,output wire fdc_media_mark_deleted,
 input wire fdc_media_rsp_valid,output wire fdc_media_rsp_ready,input wire [7:0] fdc_media_rdata,input wire [2:0] fdc_media_error,input wire fdc_media_deleted,
 output wire mem_valid,input wire mem_ready,output wire mem_write,output wire [22:0] mem_address,
 output wire [31:0] mem_wdata,output wire [3:0] mem_be,
 input wire mem_rsp_valid,output wire mem_rsp_ready,input wire [31:0] mem_rdata,input wire mem_error,
 input wire [127:0] mem_quad_rdata,input wire mem_quad_first,input wire cache_invalidate,input wire [31:0] ems_pages,
 output wire vga_valid,input wire vga_ready,output wire vga_io,vga_write,output wire [19:0] vga_address,output wire [7:0] vga_wdata,
 input wire vga_rsp_valid,output wire vga_rsp_ready,input wire [7:0] vga_rdata,input wire vga_error,
 output wire cpu_clk,cpu_reset,retired,halted,unsupported,output wire [7:0] unsupported_opcode,
 output wire [223:0] architectural_state,output wire speaker,nmi,parity_error,
 output wire [7:0] pic_irr,pic_isr,pic_imr,port_b,output wire [2:0] pit_out,
 output wire [31:0] transactions,dma_transfers,pic_acknowledges,fdc_dma_bytes,
 output wire [3:0] dma_dack_n,output wire dma_tc,dma_busy,dma_fault,
 output wire observed_io_valid,observed_io_write,output wire [15:0] observed_io_address,output wire [7:0] observed_io_wdata,observed_io_rdata,
 output wire [1:0] fdc_motors,fdc_motion_active,fdc_motion_started,output wire fdc_motion_us_tick,output wire [3:0] fdc_motion_srt,
 output wire fault,
 output reg system_reset // the RESET line of the expansion bus
);
 reg efi=0;always @(posedge clk)efi<=!efi;
 wire bridge_idle,io_idle,soft_reset_request;
 wire settings_busy;
 reg warm_pending;reg [14:0] warm_count;
 // The command lines come from the CPU clock. Their idle state is taken
 // through a service register: the warm reset waits for a quiet bus, and one
 // service clock of age does not matter to it, while the raw lines would put
 // the whole I/O ready chain behind the CPU clock.
 reg commands_idle;always @(posedge clk)commands_idle<=bus_mrdc_n&&bus_mwtc_n&&iorc_n&&iowc_n&&inta_n;
 wire warm_pulse=warm_pending && warm_count==0 && bridge_idle && io_idle && !dma_busy && commands_idle;
 wire warm_active=warm_count!=0;
 always @(posedge clk)system_reset<=reset || warm_pulse;
 always @(posedge clk)begin
  if(reset)begin warm_pending<=0;warm_count<=0;end
  else begin
   if(warm_reset || soft_reset_request)warm_pending<=1;
   if(warm_pulse)begin warm_count<=15'd24576;warm_pending<=0;end
   else if(warm_count!=0 && !settings_busy)warm_count<=warm_count-1'b1;
  end
 end
 wire [15:0] ad_out,ad_in;wire [3:0] a_out;wire bhe_n,ale,mrdc_n,mwtc_n,amwc_n,iorc_n,iowc_n,inta_n;
 wire bus_ready,cpu_grant,cpu_owned,dma_rq_n,dma_granted;
 wire dma_hrq,pic_intr;wire system_nmi;
 // Local bus shared by the CPU and the 8087 socket (RQ/GT1, TEST, INT87,
 // the status and AD lines), resolved in the generate block below.
 /* verilator lint_off UNUSEDSIGNAL */
 wire [1:0] cpu_qs;wire [2:0] cpu_status;wire [15:0] cpu_ad_oe;
 wire cpu_reset_pin,cpu_ready_pin,cpu_rq1_grant,cpu_a_oe,cpu_bhe_oe;
 /* verilator lint_on UNUSEDSIGNAL */
 wire cpu_rq1_n,ndp_busy,ndp_interrupt;
 wire bus_ale,bus_bhe_n,bus_mrdc_n,bus_mwtc_n,bus_amwc_n;wire [15:0] bus_ad;wire [3:0] bus_a;
 reg sampled_ready;reg [15:0] sampled_data;
 always @(negedge clk)begin sampled_ready<=bus_ready;sampled_data<=ad_in;end
 // Only RESET stops the CPU: its 8288 follows the status lines, and a cycle
 // withdrawn after it was announced would still run on the bus.
 palim8086_isolated #(.READY_PRE_SYNCHRONIZED(1),.COMPACT_EXECUTION_UNIT(`PC2086_COMPACT_EXECUTION_UNIT)) processor(
  .efi(efi),.power_reset(reset),.csync(1'b0),.res_n(run_enable&&!warm_active&&!reset),
  .rdy1(sampled_ready),.rdy2(1'b0),.ready_direct(1'b0),.aen1(1'b0),.aen2(1'b1),.async_mode(1'b0),
  .intr_pin(pic_intr),.nmi_pin(system_nmi||nmi_external),.test_pin(test_busy||ndp_busy),
  .clk(cpu_clk),.pclk(),.reset_pin(cpu_reset_pin),.reset(cpu_reset),.ready(cpu_ready_pin),.intr(),.nmi(),.test_busy(),
  .prefetch_enable(1'b1),.start(1'b0),.state_load(1'b0),.run(1'b1),.initial_state(224'b0),
  .architectural_state(architectural_state),.load_ready(),.idle(),.retired(retired),.unsupported(unsupported),.halted(halted),
  .interrupt_taken(),.interrupt_kind(),.unsupported_opcode(unsupported_opcode),.eu_state(),
  .ad_in(sampled_data),.rq0_n(dma_rq_n),.rq1_n(cpu_rq1_n),.rq0_drive_low(cpu_grant),.rq1_drive_low(cpu_rq1_grant),.bus_owned(cpu_owned),
  .ad_out(ad_out),.ad_oe(cpu_ad_oe),.a_status_out(a_out),.a_status_oe(cpu_a_oe),.bhe_status_out(bhe_n),.bhe_status_oe(cpu_bhe_oe),
  .status(cpu_status),.status_oe(),.lock_n(),.lock_oe(),.rd_n(),.ale(ale),.den(),.dt_r(),
  .mrdc_n(mrdc_n),.mwtc_n(mwtc_n),.amwc_n(amwc_n),.iorc_n(iorc_n),.iowc_n(iowc_n),.aiowc_n(),.inta_n(inta_n),
  .qs(cpu_qs),.phase(),.bus_kind(),.bus_address(),.bus_lanes(),.bus_data(),.queue_valid(),.queue_take(),.queue_first(),.redirect_active(),.queue_byte(),.queue_count(),.queue_contents());
 generate
  if(`PC2086_NDP_SOCKET)begin:ndp_socket
   pc2086_ndp_socket socket(.clk(clk),.cpu_clk(cpu_clk),.reset(reset),.fitted(ndp_fitted),
    .cpu_reset_pin(cpu_reset_pin),.cpu_ready_pin(cpu_ready_pin),.cpu_rq1_grant(cpu_rq1_grant),
    .cpu_qs(cpu_qs),.cpu_ad_out(ad_out),.cpu_ad_oe(cpu_ad_oe),.cpu_ad_in(sampled_data),
    .cpu_a(a_out),.cpu_a_oe(cpu_a_oe),.cpu_bhe_n(bhe_n),.cpu_bhe_oe(cpu_bhe_oe),.cpu_status(cpu_status),
    .cpu_ale(ale),.cpu_mrdc_n(mrdc_n),.cpu_mwtc_n(mwtc_n),.cpu_amwc_n(amwc_n),
    .cpu_rq1_n(cpu_rq1_n),.busy(ndp_busy),.interrupt(ndp_interrupt),
    .bus_ale(bus_ale),.bus_ad(bus_ad),.bus_a(bus_a),.bus_bhe_n(bus_bhe_n),
    .bus_mrdc_n(bus_mrdc_n),.bus_mwtc_n(bus_mwtc_n),.bus_amwc_n(bus_amwc_n));
  end else begin:empty_socket
   assign cpu_rq1_n=1'b1;assign ndp_busy=1'b0;assign ndp_interrupt=1'b0;
   assign bus_ale=ale;assign bus_ad=ad_out;assign bus_a=a_out;assign bus_bhe_n=bhe_n;
   assign bus_mrdc_n=mrdc_n;assign bus_mwtc_n=mwtc_n;assign bus_amwc_n=amwc_n;
  end
 endgenerate
 // The adapter takes its reset asynchronously: warm_pulse is shorter than a
 // CPU clock, and the CPU clock stands still in a cold reset. Register it, so
 // that no glitch of the decode reaches the CPU clock domain. The CPU itself
 // goes into RESET in the service clock that follows warm_pulse.
 reg dma_arbitration_reset;always @(posedge clk)dma_arbitration_reset<=reset||warm_pulse;
 pc2086_dma_rqgt dma_arbitration(.cpu_clk(cpu_clk),.reset(dma_arbitration_reset),.hrq(dma_hrq),.cpu_grant(cpu_grant),.cpu_reset(cpu_reset),.cpu_owned(cpu_owned),.rq_n(dma_rq_n),.granted(dma_granted));
 reg service_grant;always @(posedge clk)if(reset||warm_pulse)service_grant<=0;else service_grant<=dma_granted;
 wire c_valid,c_ready,c_write,c_io,c_inta,c_rsp,c_rsp_ready,c_error,c_word,inta_end,bus_fault;wire [19:0] c_address;wire [15:0] c_wdata,c_rdata;
 pc2086_cpu_bus bus_adapter(.clk(clk),.reset(reset),.abort(cpu_reset),.ale(bus_ale),.ad_out(bus_ad),.a_out(bus_a),.bhe_n(bus_bhe_n),
  .mrdc_n(bus_mrdc_n),.mwtc_n(bus_mwtc_n),.amwc_n(bus_amwc_n),.iorc_n(iorc_n),.iowc_n(iowc_n),.inta_n(inta_n),.ready(bus_ready),.ad_in(ad_in),.idle(bridge_idle),
  .valid(c_valid),.req_ready(c_ready),.write(c_write),.io(c_io),.inta(c_inta),.word_access(c_word),.address(c_address),.wdata(c_wdata),
  .rsp_valid(c_rsp),.rsp_ready(c_rsp_ready),.rdata(c_rdata),.error(c_error),.inta_end(inta_end),.fault(bus_fault),.transactions(transactions));
 wire dma_valid,dma_ready,dma_rsp_valid,dma_rsp_ready,dma_error;wire [19:0] dma_address;wire [1:0] dma_channel,dma_kind;
 wire d_valid,d_ready,d_write,d_rsp,d_rsp_ready,d_error;wire [19:0] d_address;wire [7:0] d_wdata,d_rdata;
 wire all_dev_valid,all_dev_ready,all_dev_write,all_dev_rsp,all_dev_rsp_ready,all_dev_error;wire [1:0] all_dev_channel;wire [7:0] all_dev_wdata,all_dev_rdata;
 wire fdc_dma_valid=all_dev_valid&&all_dev_channel==2,fdc_dma_write=all_dev_write,fdc_dma_ready,fdc_dma_rsp_valid,fdc_dma_rsp_ready,fdc_dma_error;
 wire [7:0] fdc_dma_wdata=all_dev_wdata,fdc_dma_rdata;
 assign dev_valid=all_dev_valid&&all_dev_channel!=2;assign dev_write=all_dev_write;assign dev_channel=all_dev_channel;assign dev_wdata=all_dev_wdata;
 assign all_dev_ready=all_dev_channel==2?fdc_dma_ready:dev_ready;
 assign all_dev_rsp=all_dev_channel==2?fdc_dma_rsp_valid:dev_rsp_valid;
 assign all_dev_rdata=all_dev_channel==2?fdc_dma_rdata:dev_rdata;
 assign all_dev_error=all_dev_channel==2?fdc_dma_error:dev_error;
 assign fdc_dma_rsp_ready=all_dev_rsp_ready&&all_dev_channel==2;assign dev_rsp_ready=all_dev_rsp_ready&&all_dev_channel!=2;
 pc2086_dma_transfer dma_engine(.clk(clk),.reset(reset||warm_pulse),.valid(dma_valid),.ready(dma_ready),.address(dma_address),.channel(dma_channel),.kind(dma_kind),
  .rsp_valid(dma_rsp_valid),.rsp_ready(dma_rsp_ready),.error(dma_error),
  .m_valid(d_valid),.m_ready(d_ready),.m_write(d_write),.m_address(d_address),.m_wdata(d_wdata),.m_rsp_valid(d_rsp),.m_rsp_ready(d_rsp_ready),.m_rdata(d_rdata),.m_error(d_error),
  .dev_valid(all_dev_valid),.dev_ready(all_dev_ready),.dev_write(all_dev_write),.dev_channel(all_dev_channel),.dev_wdata(all_dev_wdata),
  .dev_rsp_valid(all_dev_rsp),.dev_rsp_ready(all_dev_rsp_ready),.dev_rdata(all_dev_rdata),.dev_error(all_dev_error));
 // One accepted transaction owns its destination until the held reply is consumed.
 reg router_pending,router_dma;reg [1:0] destination;
 wire choose_dma=service_grant&&d_valid;
 wire q_valid=!router_pending&&(choose_dma?d_valid:c_valid);
 wire q_write=choose_dma?d_write:c_write,q_io=!choose_dma&&c_io,q_inta=!choose_dma&&c_inta;
 wire [19:0] q_address=choose_dma?d_address:c_address;wire [15:0] q_data=choose_dma?{8'b0,d_wdata}:c_wdata;
 wire q_word=!choose_dma && c_word;
 wire select_video=!q_inta && (q_io?(q_address[9:4]==6'h3b || q_address[9:4]==6'h3c || q_address[9:4]==6'h3d || (HD_ENABLED && q_address[9:2]==8'hc8) || (ADLIB_ENABLED && adlib_enabled && q_address[9:1]==9'h1c4) || (EMS_ENABLED && ems_enabled && q_address[9:2]==8'h98) || (EXPANSION_BUS && expansion_route)):(q_address>=20'ha0000&&q_address<20'hc0000));
 wire [1:0] selected=select_video?2:(q_io||q_inta)?1:0;
 wire m_ready,m_rsp,m_rsp_ready,m_error;wire [15:0] m_rdata;
 wire io_ready,io_rsp,io_rsp_ready,io_error;wire [7:0] io_rdata;
 wire q_ready=selected==2?vga_ready:selected==1?io_ready:m_ready;
 wire q_rsp=destination==2?vga_rsp_valid:destination==1?io_rsp:m_rsp;
 wire [15:0] q_rdata=destination==2?{8'hff,vga_rdata}:destination==1?{8'hff,io_rdata}:m_rdata;
 wire q_error=destination==2?vga_error:destination==1?io_error:m_error;
 wire q_rsp_ready=router_dma?d_rsp_ready:c_rsp_ready;
 assign c_ready=!router_pending&&!choose_dma&&q_ready;assign d_ready=!router_pending&&choose_dma&&q_ready;
 assign c_rsp=router_pending&&!router_dma&&q_rsp;assign d_rsp=router_pending&&router_dma&&q_rsp;
 assign c_rdata=q_rdata;assign d_rdata=q_rdata[7:0];assign c_error=q_error;assign d_error=q_error;
 assign vga_valid=q_valid&&selected==2;assign vga_io=q_io;assign vga_write=q_write;assign vga_address=q_address;assign vga_wdata=q_data[7:0];
 assign vga_rsp_ready=router_pending&&destination==2&&q_rsp_ready;
 assign io_rsp_ready=router_pending&&destination==1&&q_rsp_ready;
 assign m_rsp_ready=router_pending&&destination==0&&q_rsp_ready;
 always @(posedge clk)begin
  if(reset)begin router_pending<=0;router_dma<=0;destination<=0;end
  else begin
   if(q_valid&&q_ready)begin router_pending<=1;router_dma<=choose_dma;destination<=selected;end
   if(router_pending&&q_rsp&&q_rsp_ready)router_pending<=0;
  end
 end
 assign device_cycle_complete=dma_rsp_valid && dma_rsp_ready;
 pc2086_cached_memory #(.HD_ENABLED(HD_ENABLED),.INDEX_BITS(CACHE_INDEX_BITS),.WRITE_ALLOCATE(CACHE_WRITE_ALLOCATE)) memory(.ems_enabled(EMS_ENABLED && ems_enabled),.ems_pages(ems_pages),
  .mem_quad_rdata(mem_quad_rdata),.mem_quad_first(mem_quad_first),.cache_invalidate(cache_invalidate),.cache_bypass(choose_dma && dma_channel==0),.hd_rom_ready(hd_rom_ready),.clk(clk),.reset(reset),.valid(q_valid&&selected==0),.write(q_write),.word_access(q_word),.address(q_address),.wdata(q_data),
  .ready(m_ready),.rsp_valid(m_rsp),.rsp_ready(m_rsp_ready),.rdata(m_rdata),.error(m_error),.parity_error(parity_error),
  .mem_valid(mem_valid),.mem_ready(mem_ready),.mem_write(mem_write),.mem_address(mem_address),.mem_wdata(mem_wdata),.mem_be(mem_be),
  .mem_rsp_valid(mem_rsp_valid),.mem_rsp_ready(mem_rsp_ready),.mem_rdata(mem_rdata),.mem_error(mem_error));
 wire io_valid=q_valid&&selected==1,io_write=q_write,io_inta=q_inta;wire [15:0] io_address=q_address[15:0];wire [7:0] io_wdata=q_data[7:0];
 pc2086_io #(.MEDIA_TIMEOUT_CLOCKS(MEDIA_TIMEOUT_CLOCKS),.DUMMY_PORTS(DUMMY_PORTS),.BOARD_TIME(BOARD_TIME)) devices(.clk(clk),.reset(reset),.warm(warm_pulse),.valid(io_valid),.write(io_write),.inta(io_inta),.inta_end(inta_end),
  .address(io_address),.wdata(io_wdata),.ready(io_ready),.rsp_valid(io_rsp),.rsp_ready(io_rsp_ready),.rdata(io_rdata),.error(io_error),.idle(io_idle),
  .parity_error(parity_error),.ndp_irq(ndp_interrupt),.grant(service_grant),.reset_request(soft_reset_request),.nmi(system_nmi),.*);
 assign nmi=system_nmi||nmi_external;assign fault=bus_fault||dma_fault;
 assign observed_io_valid=io_valid&&io_ready;assign observed_io_write=io_write;assign observed_io_address=io_address;assign observed_io_wdata=io_wdata;
 assign observed_io_rdata=io_rdata;
endmodule
