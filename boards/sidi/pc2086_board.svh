// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// Choices of the SiDi board (Cyclone IV E) for the sources both boards share.
`ifndef PC2086_BOARD_SVH
`define PC2086_BOARD_SVH
// Block RAM type requested for inferred memories.
`define PC2086_RAM "M9K"
`define PC2086_RAM_NO_RW_CHECK "M9K, no_rw_check"
// Embedded multipliers for the keyboard controller timing model: this device
// has them free and logic cells are the scarce resource.
`define PC2086_KEYBOARD_DSP
// The smaller implementation of the 8086 execution unit, same results and
// clocks: it leaves room on this device for the machine's options.
`define PC2086_COMPACT_EXECUTION_UNIT 1'b1
// No 8087 socket: the 8086 bus as with the socket empty.
`define PC2086_NDP_SOCKET 1'b0
`endif
