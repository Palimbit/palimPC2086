// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// Top level of the SiDi board: PLLs, reset release, SDRAM pads, SPI output
// enable, the machine and its services, VGA, LED and audio outputs.
module pc2086_sidi_top(
 input wire CLOCK_27,SPI_SCK,SPI_DI,SPI_SS2,SPI_SS3,CONF_DATA0,input wire UART_RXD,output wire UART_TXD,
 inout wire SPI_DO,output wire [12:0] SDRAM_A,output wire [1:0] SDRAM_BA,
 output wire SDRAM_nCS,SDRAM_nRAS,SDRAM_nCAS,SDRAM_nWE,SDRAM_CKE,SDRAM_CLK,SDRAM_DQML,SDRAM_DQMH,inout wire [15:0] SDRAM_DQ,
 output wire [5:0] VGA_R,VGA_G,VGA_B,output wire VGA_HS,VGA_VS,LED,AUDIO_L,AUDIO_R);
 wire clk,forwarded,video_clk,locked,video_locked;reg [2:0] release_pipe=0;
 wire video_request_low,video_selected_low;
 pc2086_sidi_pll pll(.reset(reset),.request_low(video_request_low),.selected_low(video_selected_low),.clock_27(CLOCK_27),.service(clk),.forwarded(forwarded),.video(video_clk),.locked(locked),.video_locked(video_locked));
 wire all_locked=locked && video_locked;
 always @(posedge clk or negedge all_locked)if(!all_locked)release_pipe<=0;else release_pipe<={release_pipe[1:0],1'b1};
 wire reset=!release_pipe[2];wire [15:0] dq_o,dq_i;wire dq_oe;wire [1:0] dqm;
 pc2086_sdram_phy phy(.clk(clk),.forwarded(forwarded),.dq_o(dq_o),.dq_oe(dq_oe),.dq_i(dq_i),.SDRAM_DQ(SDRAM_DQ),.SDRAM_CLK(SDRAM_CLK));
 assign SDRAM_DQML=dqm[0];assign SDRAM_DQMH=dqm[1];wire miso,bios_ready,management_error,core_fault,audio_dac;
 // The SPI transport has its own reset and does not access SDRAM directly.
 // Keep bus ownership solely on chip selects: core-ID/configuration is valid
 // before SDRAM initialization. The loader still waits for real memory ready
 // and verifies the original ROM bytes before releasing the guest CPU.
 assign SPI_DO=(!SPI_SS2 || !SPI_SS3 || !CONF_DATA0)?miso:1'bz;
 `ifdef PC2086_HD
 localparam HD_ENABLED=1;
 `else
 localparam HD_ENABLED=0;
 `endif
 `ifdef PC2086_ADLIB
 localparam ADLIB_ENABLED=1;
 `else
 localparam ADLIB_ENABLED=0;
 `endif
 pc2086_sidi_platform #(.HD_ENABLED(HD_ENABLED),.ADLIB_ENABLED(ADLIB_ENABLED)) platform(.video_request_low(video_request_low),.video_selected_low(video_selected_low),.clk(clk),.video_clk(video_clk),.reset(reset),.spi_sck(SPI_SCK),.spi_mosi(SPI_DI),.spi_ss2_n(SPI_SS2),.spi_ss3_n(SPI_SS3),.spi_user_n(CONF_DATA0),.spi_miso(miso),
  .uart_rx(UART_RXD),.uart_tx(UART_TXD),.initialized(),.bios_ready(bios_ready),.management_error(management_error),.core_fault(core_fault),.speaker(),.audio_dac(audio_dac),
  .red(VGA_R),.green(VGA_G),.blue(VGA_B),.hsync(VGA_HS),.vsync(VGA_VS),.sd_address(SDRAM_A),.sd_bank(SDRAM_BA),.sd_cs_n(SDRAM_nCS),.sd_ras_n(SDRAM_nRAS),.sd_cas_n(SDRAM_nCAS),.sd_we_n(SDRAM_nWE),.sd_cke(SDRAM_CKE),.sd_dqm(dqm),.dq_o(dq_o),.dq_oe(dq_oe),.dq_i(dq_i));
 reg [23:0] heartbeat;always @(posedge clk)if(reset)heartbeat<=0;else heartbeat<=heartbeat+1'b1;
 (* altera_attribute="-name SYNCHRONIZER_IDENTIFICATION FORCED_IF_ASYNCHRONOUS" *) reg [1:0] fault_sync=0;
 always @(posedge clk)if(reset)fault_sync<=0;else fault_sync<={fault_sync[0],core_fault || management_error};
 assign LED=fault_sync[1]?heartbeat[22]:!bios_ready;
 assign AUDIO_L=audio_dac && !reset;assign AUDIO_R=audio_dac && !reset;
endmodule
