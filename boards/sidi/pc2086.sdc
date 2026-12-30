# SPDX-License-Identifier: GPL-3.0-or-later
# Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
# SiDi pin profile. Budgets from the documented platform reference; the board
# timing has not been measured electrically.
create_clock -name osc27 -period 37.037037 [get_ports CLOCK_27]
create_clock -name spi -period 41.666667 [get_ports SPI_SCK]
derive_pll_clocks
derive_clock_uncertainty
set service [get_clocks {*|service_pll|auto_generated|pll1|clk[1]}]
set video_high [get_clocks {*|video_pll|auto_generated|pll1|clk[0]}]
set video_low [get_clocks {*|video_pll|auto_generated|pll1|clk[1]}]
# Both PLL outputs feed one gated mux, so only one reaches the raster.
set video [add_to_collection $video_high $video_low]
set_clock_groups -exclusive -group $video_high -group $video_low
set service_pin [get_pins {pll|service_pll|auto_generated|pll1|clk[1]}]
set forward_pin [get_pins {pll|service_pll|auto_generated|pll1|clk[0]}]
if {[get_collection_size $service]!=1 || [get_collection_size $video]!=2} {error "PLL clock identity not unique"}
create_generated_clock -name efi -source $service_pin -divide_by 2 [get_registers {platform|machine|system_core|motherboard|efi}]
create_generated_clock -name cpu -source [get_registers {platform|machine|system_core|motherboard|efi}] -edges {1 3 7} [get_registers {platform|machine|system_core|motherboard|processor|frontend|clock_generator|cpu_clk}]
create_generated_clock -name sdram_pin -source $forward_pin -divide_by 1 [get_ports SDRAM_CLK]
# MT48LC16M16A2-75 CL2 + platform flight allowances; not measured on this core.
set_input_delay -clock sdram_pin -max 6.6 [get_ports {SDRAM_DQ[*]}]
set_input_delay -clock sdram_pin -min 1.8 [get_ports {SDRAM_DQ[*]}]
set_output_delay -clock sdram_pin -max 2.0 [get_ports {SDRAM_A[*] SDRAM_BA[*] SDRAM_nCS SDRAM_nRAS SDRAM_nCAS SDRAM_nWE SDRAM_CKE SDRAM_DQML SDRAM_DQMH SDRAM_DQ[*]}]
set_output_delay -clock sdram_pin -min -1.3 [get_ports {SDRAM_A[*] SDRAM_BA[*] SDRAM_nCS SDRAM_nRAS SDRAM_nCAS SDRAM_nWE SDRAM_CKE SDRAM_DQML SDRAM_DQMH SDRAM_DQ[*]}]
foreach_in_collection vgaclk $video {
 set_output_delay -add_delay -clock $vgaclk -max 2.0 [get_ports {VGA_R[*] VGA_G[*] VGA_B[*] VGA_HS VGA_VS}]
 set_output_delay -add_delay -clock $vgaclk -min 0.0 [get_ports {VGA_R[*] VGA_G[*] VGA_B[*] VGA_HS VGA_VS}]
}
set_output_delay -clock $service -max 2.0 [get_ports {LED AUDIO_L AUDIO_R UART_TXD}]
set_output_delay -clock $service -min 0.0 [get_ports {LED AUDIO_L AUDIO_R UART_TXD}]
set_input_delay -clock $service -max 0.0 [get_ports UART_RXD]
set_input_delay -clock $service -min 0.0 [get_ports UART_RXD]
# AT91SAM7S native mode3/0; timing assumptions retained, no broad CDC cuts.
set_input_delay -clock spi -clock_fall -max 2.5 [get_ports SPI_DI]
set_input_delay -clock spi -clock_fall -min -0.5 [get_ports SPI_DI]
# PC2086 accepted exception, own physical regression ceiling, not SAM7S closure.
set SPI_MISO_EXCEPTION_ID pc2086-sam7s-miso-20261116
set SPI_MISO_PIN_LIMIT_NS 6.010
set SAM7S_MISO_INFO_BUDGET_NS 4.130
set spi_tx_reg [get_registers {*|spi|tx_bit}]
if {[get_collection_size $spi_tx_reg]!=1} {error "PC2086 MISO transmitter missing"}
set_output_delay -clock spi -clock_fall -max 0.0 [get_ports SPI_DO]
set_max_delay $SPI_MISO_PIN_LIMIT_NS -from $spi_tx_reg -to [get_ports SPI_DO]
set_output_delay -clock spi -clock_fall -min 0.0 [get_ports SPI_DO]
set_input_delay -clock spi -max 2.0 [get_ports {SPI_SS2 SPI_SS3 CONF_DATA0}]
set_input_delay -clock spi -min 0.0 [get_ports {SPI_SS2 SPI_SS3 CONF_DATA0}]
# Remaining CDC paths are deliberately reported until separately qualified.

# Protocol-qualified CDC and published MiST select setup contract.
source pc2086-cdc.sdc
