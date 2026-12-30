// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (c) 2026 rtzor (Palimbit). See LICENSE.
// About page of the menu (page 4), the same text on both boards. Before use
// the board defines PC2086_ABOUT_LINE, the start of one text line in its menu
// syntax, PC2086_ABOUT_BOARD, its name, and PC2086_ABOUT_THIRD_PARTY, the
// third-party modules compiled in its build, and includes build_id.v. The
// board places, in this order: HEAD, SOUNDS, its own framework line, README
// and TAIL. Lines hold at most 28 characters and no comma, which
// ends the text in both menus. The MiSTer page holds at most
// 15 rows: with more, Back falls below the 16-row OSD and the menu hangs
// (tools/menu_rows.py checks it). The SiDi menu string must stay below 1024
// bytes. The README next to the RBF carries the full credits, licenses, the
// models and the port and interrupt settings.
`define PC2086_ABOUT_HEAD \
 `PC2086_ABOUT_LINE,"PC2086 for ",`PC2086_ABOUT_BOARD,";", \
 `PC2086_ABOUT_LINE,"Core by rtzor;", \
 `PC2086_ABOUT_LINE,"palimbit.com;", \
 `PC2086_ABOUT_LINE,"GPL-3.0-or-later;", \
 `PC2086_ABOUT_LINE,"Version 0.1.0;", \
 "P4-;", \
 `PC2086_ABOUT_LINE,"Third-party components:;", \
 `PC2086_ABOUT_LINE,`PC2086_ABOUT_THIRD_PARTY,";"
`define PC2086_ABOUT_SOUNDS \
 `PC2086_ABOUT_LINE,"Sounds: del Campo/Bortolin;"
`define PC2086_ABOUT_README \
 `PC2086_ABOUT_LINE,"More in README;"
`define PC2086_ABOUT_TAIL \
 "P4-;", \
 `PC2086_ABOUT_LINE,"Build ",`BUILD_DATE,";"
