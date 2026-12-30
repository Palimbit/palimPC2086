// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// Choices of the MiSTer board (Cyclone V) for the sources both boards share.
`ifndef PC2086_BOARD_SVH
`define PC2086_BOARD_SVH
// Block RAM type requested for inferred memories.
`define PC2086_RAM "M10K"
`define PC2086_RAM_NO_RW_CHECK "M10K, no_rw_check"
// The standard implementation of the 8086 execution unit.
`define PC2086_COMPACT_EXECUTION_UNIT 1'b0
// The 8087 socket, with the palim8087 coprocessor (OSD option 8087).
`define PC2086_NDP_SOCKET 1'b1
`endif
