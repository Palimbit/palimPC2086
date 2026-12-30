// Generated using GHDL6.0.0 from devsaurus/t48 837bd24f8a93275e0233c679b4f00e344bb4e912; originals and recipe in upstream/ and ORIGIN.json.
/*
-------------------------------------------------------------------------------
--
-- T48 Microcontroller Core
--
-- Copyright (c) 2004, 2005, Arnim Laeuger (arniml@opencores.org)
--
-- All rights reserved
--
-- Redistribution and use in source and synthezised forms, with or without
-- modification, are permitted provided that the following conditions are met:
--
-- Redistributions of source code must retain the above copyright notice,
-- this list of conditions and the following disclaimer.
--
-- Redistributions in synthesized form must reproduce the above copyright
-- notice, this list of conditions and the following disclaimer in the
-- documentation and/or other materials provided with the distribution.
--
-- Neither the name of the author nor the names of other contributors may
-- be used to endorse or promote products derived from this software without
-- specific prior written permission.
--
-- THIS SOFTWARE IS PROVIDED BY THE COPYRIGHT HOLDERS AND CONTRIBUTORS "AS IS"
-- AND ANY EXPRESS OR IMPLIED WARRANTIES, INCLUDING, BUT NOT LIMITED TO,
-- THE IMPLIED WARRANTIES OF MERCHANTABILITY AND FITNESS FOR A PARTICULAR
-- PURPOSE ARE DISCLAIMED. IN NO EVENT SHALL THE AUTHOR OR CONTRIBUTORS BE
-- LIABLE FOR ANY DIRECT, INDIRECT, INCIDENTAL, SPECIAL, EXEMPLARY, OR
-- CONSEQUENTIAL DAMAGES (INCLUDING, BUT NOT LIMITED TO, PROCUREMENT OF
-- SUBSTITUTE GOODS OR SERVICES; LOSS OF USE, DATA, OR PROFITS; OR BUSINESS
-- INTERRUPTION) HOWEVER CAUSED AND ON ANY THEORY OF LIABILITY, WHETHER IN
-- CONTRACT, STRICT LIABILITY, OR TORT (INCLUDING NEGLIGENCE OR OTHERWISE)
-- ARISING IN ANY WAY OUT OF THE USE OF THIS SOFTWARE, EVEN IF ADVISED OF THE
-- POSSIBILITY OF SUCH DAMAGE.
--
-- Please report bugs to the author, but before you do so, please
-- make sure that this is not a derivative work and that
-- you have the latest version of this file.
--
-- Limitations :
-- =============
--
-- Compared to the original MCS-48 architecture, the following limitations
-- apply:
--
--   * Single-step mode not implemented.
--     Not selected for future implementation.
--
--   * Reading of internal Program Memory not implemented.
--     Not selected for future implementation.
--
-------------------------------------------------------------------------------

*/
module t48_int_Brtl
  (input  clk_i,
   input  res_i,
   input  en_clk_i,
   input  xtal_i,
   input  xtal_en_i,
   input  [2:0] clk_mstate_i,
   input  jtf_executed_i,
   input  tim_overflow_i,
   output tf_o,
   input  en_tcnti_i,
   input  dis_tcnti_i,
   input  int_n_i,
   input  ale_i,
   input  last_cycle_i,
   input  en_i_i,
   input  dis_i_i,
   output ext_int_o,
   output tim_int_o,
   input  retr_executed_i,
   input  int_executed_i,
   output int_pending_o,
   output int_in_progress_o);
  wire [1:0] int_state_s;
  wire [1:0] int_state_q;
  wire timer_flag_q;
  wire timer_overflow_q;
  wire timer_int_enable_q;
  wire int_q;
  wire int_enable_q;
  wire ale_q;
  wire int_type_q;
  wire int_in_progress_q;
  wire n4792;
  wire n4794;
  wire n4795;
  wire [1:0] n4797;
  wire n4799;
  wire [1:0] n4801;
  wire n4803;
  wire [1:0] n4805;
  wire n4807;
  wire [2:0] n4808;
  reg [1:0] n4810;
  wire n4813;
  wire n4816;
  wire n4818;
  wire n4819;
  wire n4820;
  wire n4821;
  wire n4822;
  wire n4824;
  wire n4826;
  wire n4828;
  wire n4830;
  wire n4832;
  wire n4834;
  wire n4835;
  wire n4836;
  wire n4837;
  wire n4839;
  wire n4846;
  wire n4847;
  wire n4848;
  wire n4850;
  wire n4851;
  wire n4853;
  wire n4884;
  wire n4886;
  wire n4887;
  wire n4888;
  wire n4896;
  wire n4897;
  wire n4899;
  wire n4915;
  wire n4916;
  wire n4918;
  wire n4920;
  wire n4921;
  wire [1:0] n4922;
  reg [1:0] n4923;
  wire n4924;
  reg n4925;
  wire n4926;
  reg n4927;
  wire n4928;
  reg n4929;
  wire n4930;
  reg n4931;
  wire n4932;
  reg n4933;
  wire n4934;
  reg n4935;
  wire n4936;
  reg n4937;
  wire n4938;
  reg n4939;
  assign tf_o = n4915; //(module output)
  assign ext_int_o = int_type_q; //(module output)
  assign tim_int_o = n4916; //(module output)
  assign int_pending_o = n4918; //(module output)
  assign int_in_progress_o = n4921; //(module output)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:86:10 */
  assign int_state_s = n4810; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:87:10 */
  assign int_state_q = n4923; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:89:10 */
  assign timer_flag_q = n4925; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:90:10 */
  assign timer_overflow_q = n4927; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:91:10 */
  assign timer_int_enable_q = n4929; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:92:10 */
  assign int_q = n4931; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:93:10 */
  assign int_enable_q = n4933; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:94:10 */
  assign ale_q = n4935; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:95:10 */
  assign int_type_q = n4937; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:96:10 */
  assign int_in_progress_q = n4939; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:118:30 */
  assign n4792 = last_cycle_i & int_in_progress_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:119:42 */
  assign n4794 = clk_mstate_i == 3'b100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:119:25 */
  assign n4795 = n4794 & n4792;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:118:9 */
  assign n4797 = n4795 ? 2'b01 : int_state_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:117:7 */
  assign n4799 = int_state_q == 2'b00;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:124:9 */
  assign n4801 = int_executed_i ? 2'b10 : int_state_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:123:7 */
  assign n4803 = int_state_q == 2'b01;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:129:9 */
  assign n4805 = retr_executed_i ? 2'b00 : int_state_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:128:7 */
  assign n4807 = int_state_q == 2'b10;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:116:5 */
  assign n4808 = {n4807, n4803, n4799};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:116:5 */
  always @*
    case (n4808)
      3'b100: n4810 = n4805;
      3'b010: n4810 = n4801;
      3'b001: n4810 = n4797;
      default: n4810 = 2'b00;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:153:14 */
  assign n4813 = ~res_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:169:9 */
  assign n4816 = tim_overflow_i ? 1'b1 : timer_flag_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:167:9 */
  assign n4818 = jtf_executed_i ? 1'b0 : n4816;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:173:24 */
  assign n4819 = ~int_type_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:173:36 */
  assign n4820 = int_executed_i & n4819;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:174:11 */
  assign n4821 = ~timer_int_enable_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:173:56 */
  assign n4822 = n4820 | n4821;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:176:9 */
  assign n4824 = tim_overflow_i ? 1'b1 : timer_overflow_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:173:9 */
  assign n4826 = n4822 ? 1'b0 : n4824;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:182:9 */
  assign n4828 = en_tcnti_i ? 1'b1 : timer_int_enable_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:180:9 */
  assign n4830 = dis_tcnti_i ? 1'b0 : n4828;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:188:9 */
  assign n4832 = en_i_i ? 1'b1 : int_enable_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:186:9 */
  assign n4834 = dis_i_i ? 1'b0 : n4832;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:194:22 */
  assign n4835 = int_enable_q & int_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:194:40 */
  assign n4836 = n4835 | timer_overflow_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:197:14 */
  assign n4837 = ~int_in_progress_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:198:45 */
  assign n4839 = int_enable_q & int_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\t48_pack-p.vhd:64:5 */
  assign n4846 = n4839 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:194:9 */
  assign n4847 = n4848 ? n4846 : int_type_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:194:9 */
  assign n4848 = n4837 & n4836;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:194:9 */
  assign n4850 = n4836 ? 1'b1 : int_in_progress_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:192:9 */
  assign n4851 = retr_executed_i ? int_type_q : n4847;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:192:9 */
  assign n4853 = retr_executed_i ? 1'b0 : n4850;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:219:14 */
  assign n4884 = ~res_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:228:11 */
  assign n4886 = ~ale_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:227:25 */
  assign n4887 = n4886 & last_cycle_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:228:22 */
  assign n4888 = ale_i & n4887;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\t48_pack-p.vhd:73:5 */
  assign n4896 = int_n_i ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:229:20 */
  assign n4897 = ~n4896;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:224:7 */
  assign n4899 = n4888 & xtal_en_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\t48_pack-p.vhd:64:5 */
  assign n4915 = timer_flag_q ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:244:35 */
  assign n4916 = ~int_type_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:245:36 */
  assign n4918 = int_state_q == 2'b01;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:246:58 */
  assign n4920 = int_state_q != 2'b00;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:246:42 */
  assign n4921 = n4920 & int_in_progress_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:162:5 */
  assign n4922 = en_clk_i ? int_state_s : int_state_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:162:5 */
  always @(posedge clk_i or posedge n4813)
    if (n4813)
      n4923 <= 2'b00;
    else
      n4923 <= n4922;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:162:5 */
  assign n4924 = en_clk_i ? n4818 : timer_flag_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:162:5 */
  always @(posedge clk_i or posedge n4813)
    if (n4813)
      n4925 <= 1'b0;
    else
      n4925 <= n4924;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:162:5 */
  assign n4926 = en_clk_i ? n4826 : timer_overflow_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:162:5 */
  always @(posedge clk_i or posedge n4813)
    if (n4813)
      n4927 <= 1'b0;
    else
      n4927 <= n4926;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:162:5 */
  assign n4928 = en_clk_i ? n4830 : timer_int_enable_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:162:5 */
  always @(posedge clk_i or posedge n4813)
    if (n4813)
      n4929 <= 1'b0;
    else
      n4929 <= n4928;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:223:5 */
  assign n4930 = n4899 ? n4897 : int_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:223:5 */
  always @(posedge xtal_i or posedge n4884)
    if (n4884)
      n4931 <= 1'b0;
    else
      n4931 <= n4930;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:162:5 */
  assign n4932 = en_clk_i ? n4834 : int_enable_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:162:5 */
  always @(posedge clk_i or posedge n4813)
    if (n4813)
      n4933 <= 1'b0;
    else
      n4933 <= n4932;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:223:5 */
  assign n4934 = xtal_en_i ? ale_i : ale_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:223:5 */
  always @(posedge xtal_i or posedge n4884)
    if (n4884)
      n4935 <= 1'b0;
    else
      n4935 <= n4934;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:162:5 */
  assign n4936 = en_clk_i ? n4851 : int_type_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:162:5 */
  always @(posedge clk_i or posedge n4813)
    if (n4813)
      n4937 <= 1'b0;
    else
      n4937 <= n4936;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:162:5 */
  assign n4938 = en_clk_i ? n4853 : int_in_progress_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\int.vhd:162:5 */
  always @(posedge clk_i or posedge n4813)
    if (n4813)
      n4939 <= 1'b0;
    else
      n4939 <= n4938;
endmodule

module t48_psw_Brtl
  (input  clk_i,
   input  res_i,
   input  en_clk_i,
   input  [7:0] data_i,
   output [7:0] data_o,
   input  read_psw_i,
   input  read_sp_i,
   input  write_psw_i,
   input  write_sp_i,
   input  special_data_i,
   input  inc_stackp_i,
   input  dec_stackp_i,
   input  write_carry_i,
   input  write_aux_carry_i,
   input  write_f0_i,
   input  write_bs_i,
   output carry_o,
   input  aux_carry_i,
   output aux_carry_o,
   output f0_o,
   output bs_o);
  wire [3:0] psw_q;
  wire [2:0] sp_q;
  wire n4736;
  wire [3:0] n4738;
  wire [3:0] n4739;
  wire [2:0] n4740;
  wire [2:0] n4741;
  wire [2:0] n4743;
  wire [2:0] n4744;
  wire [2:0] n4746;
  wire [2:0] n4747;
  wire n4748;
  wire n4749;
  wire n4751;
  wire n4752;
  wire n4754;
  wire n4755;
  wire n4756;
  wire n4757;
  wire [3:0] n4758;
  wire [3:0] n4770;
  localparam [7:0] n4771 = 8'b11111111;
  wire [3:0] n4772;
  wire [3:0] n4774;
  wire [3:0] n4775;
  wire n4777;
  wire n4778;
  wire n4779;
  wire n4780;
  wire [7:0] n4781;
  wire [3:0] n4782;
  reg [3:0] n4783;
  wire [2:0] n4784;
  reg [2:0] n4785;
  assign data_o = n4781; //(module output)
  assign carry_o = n4777; //(module output)
  assign aux_carry_o = n4778; //(module output)
  assign f0_o = n4779; //(module output)
  assign bs_o = n4780; //(module output)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\psw.vhd:96:10 */
  assign psw_q = n4783; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\psw.vhd:98:10 */
  assign sp_q = n4785; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\psw.vhd:114:14 */
  assign n4736 = ~res_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\psw.vhd:123:27 */
  assign n4738 = data_i[7:4]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\psw.vhd:122:9 */
  assign n4739 = write_psw_i ? n4738 : psw_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\psw.vhd:126:34 */
  assign n4740 = data_i[2:0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\psw.vhd:125:9 */
  assign n4741 = write_sp_i ? n4740 : sp_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\psw.vhd:131:25 */
  assign n4743 = sp_q + 3'b001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\psw.vhd:130:9 */
  assign n4744 = inc_stackp_i ? n4743 : n4741;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\psw.vhd:135:25 */
  assign n4746 = sp_q - 3'b001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\psw.vhd:134:9 */
  assign n4747 = dec_stackp_i ? n4746 : n4744;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\psw.vhd:96:10 */
  assign n4748 = n4739[3]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\psw.vhd:139:9 */
  assign n4749 = write_carry_i ? special_data_i : n4748;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\psw.vhd:96:10 */
  assign n4751 = n4739[2]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\psw.vhd:143:9 */
  assign n4752 = write_aux_carry_i ? aux_carry_i : n4751;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\psw.vhd:96:10 */
  assign n4754 = n4739[1]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\psw.vhd:147:9 */
  assign n4755 = write_f0_i ? special_data_i : n4754;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\psw.vhd:96:10 */
  assign n4756 = n4739[0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\psw.vhd:151:9 */
  assign n4757 = write_bs_i ? special_data_i : n4756;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\psw.vhd:119:7 */
  assign n4758 = {n4749, n4752, n4755, n4757};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\psw.vhd:177:5 */
  assign n4770 = read_psw_i ? psw_q : 4'b1111;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\psw.vhd:56:5 */
  assign n4772 = n4771[3:0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\psw.vhd:182:33 */
  assign n4774 = {1'b1, sp_q};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\psw.vhd:181:5 */
  assign n4775 = read_sp_i ? n4774 : n4772;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\psw.vhd:202:23 */
  assign n4777 = psw_q[3]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\psw.vhd:203:23 */
  assign n4778 = psw_q[2]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\psw.vhd:204:23 */
  assign n4779 = psw_q[1]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\psw.vhd:205:23 */
  assign n4780 = psw_q[0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\psw.vhd:56:5 */
  assign n4781 = {n4770, n4775};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\psw.vhd:118:5 */
  assign n4782 = en_clk_i ? n4758 : psw_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\psw.vhd:118:5 */
  always @(posedge clk_i or posedge n4736)
    if (n4736)
      n4783 <= 4'b0000;
    else
      n4783 <= n4782;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\psw.vhd:118:5 */
  assign n4784 = en_clk_i ? n4747 : sp_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\psw.vhd:118:5 */
  always @(posedge clk_i or posedge n4736)
    if (n4736)
      n4785 <= 3'b000;
    else
      n4785 <= n4784;
endmodule

module t48_pmem_ctrl_Brtl
  (input  clk_i,
   input  res_i,
   input  en_clk_i,
   input  [7:0] data_i,
   output [7:0] data_o,
   input  write_pcl_i,
   input  read_pcl_i,
   input  write_pch_i,
   input  read_pch_i,
   input  inc_pc_i,
   input  write_pmem_addr_i,
   input  [1:0] addr_type_i,
   input  read_pmem_i,
   output [11:0] pmem_addr_o,
   input  [7:0] pmem_data_i);
  wire [11:0] program_counter_q;
  wire [11:0] pmem_addr_s;
  wire [11:0] pmem_addr_q;
  wire n4662;
  wire [3:0] n4664;
  wire [10:0] n4665;
  wire [10:0] n4667;
  wire [10:0] n4668;
  wire [10:0] n4669;
  wire [7:0] n4670;
  wire [7:0] n4671;
  wire [7:0] n4672;
  wire [2:0] n4673;
  wire [2:0] n4674;
  wire [2:0] n4675;
  wire n4676;
  wire n4677;
  wire n4678;
  wire [11:0] n4679;
  wire [7:0] n4680;
  wire [7:0] n4681;
  wire [3:0] n4682;
  wire [3:0] n4683;
  wire [3:0] n4684;
  wire [11:0] n4686;
  wire n4688;
  wire n4698;
  wire n4700;
  wire n4703;
  wire [2:0] n4704;
  wire [7:0] n4705;
  reg [7:0] n4706;
  wire [3:0] n4707;
  reg [3:0] n4708;
  wire [7:0] n4712;
  wire [3:0] n4713;
  wire [3:0] n4715;
  wire [3:0] n4716;
  wire [3:0] n4717;
  wire [3:0] n4718;
  wire [3:0] n4720;
  wire [7:0] n4721;
  wire [7:0] n4722;
  wire [11:0] n4725;
  wire [11:0] n4726;
  reg [11:0] n4727;
  wire [11:0] n4728;
  reg [11:0] n4729;
  assign data_o = n4722; //(module output)
  assign pmem_addr_o = pmem_addr_q; //(module output)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\pmem_ctrl.vhd:93:10 */
  assign program_counter_q = n4727; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\pmem_ctrl.vhd:97:10 */
  assign pmem_addr_s = n4725; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\pmem_ctrl.vhd:98:10 */
  assign pmem_addr_q = n4729; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\pmem_ctrl.vhd:110:14 */
  assign n4662 = ~res_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\pmem_ctrl.vhd:122:28 */
  assign n4664 = data_i[3:0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\pmem_ctrl.vhd:128:30 */
  assign n4665 = program_counter_q[10:0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\pmem_ctrl.vhd:128:49 */
  assign n4667 = n4665 + 11'b00000000001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\pmem_ctrl.vhd:93:10 */
  assign n4668 = program_counter_q[10:0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\pmem_ctrl.vhd:123:9 */
  assign n4669 = inc_pc_i ? n4667 : n4668;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\pmem_ctrl.vhd:123:9 */
  assign n4670 = n4669[7:0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\pmem_ctrl.vhd:93:10 */
  assign n4671 = program_counter_q[7:0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\pmem_ctrl.vhd:120:9 */
  assign n4672 = write_pch_i ? n4671 : n4670;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\pmem_ctrl.vhd:123:9 */
  assign n4673 = n4669[10:8]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\pmem_ctrl.vhd:122:28 */
  assign n4674 = n4664[2:0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\pmem_ctrl.vhd:120:9 */
  assign n4675 = write_pch_i ? n4674 : n4673;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\pmem_ctrl.vhd:122:28 */
  assign n4676 = n4664[3]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\pmem_ctrl.vhd:93:10 */
  assign n4677 = program_counter_q[11]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\pmem_ctrl.vhd:120:9 */
  assign n4678 = write_pch_i ? n4676 : n4677;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\pmem_ctrl.vhd:118:9 */
  assign n4679 = {n4678, n4675, n4672};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\pmem_ctrl.vhd:118:9 */
  assign n4680 = n4679[7:0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\pmem_ctrl.vhd:118:9 */
  assign n4681 = write_pcl_i ? data_i : n4680;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\pmem_ctrl.vhd:118:9 */
  assign n4682 = n4679[11:8]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\pmem_ctrl.vhd:93:10 */
  assign n4683 = program_counter_q[11:8]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\pmem_ctrl.vhd:118:9 */
  assign n4684 = write_pcl_i ? n4683 : n4682;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\pmem_ctrl.vhd:115:7 */
  assign n4686 = {n4684, n4681};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\pmem_ctrl.vhd:115:7 */
  assign n4688 = write_pmem_addr_i & en_clk_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\pmem_ctrl.vhd:160:7 */
  assign n4698 = addr_type_i == 2'b00;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\pmem_ctrl.vhd:164:7 */
  assign n4700 = addr_type_i == 2'b01;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\pmem_ctrl.vhd:170:7 */
  assign n4703 = addr_type_i == 2'b10;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\pmem_ctrl.vhd:159:5 */
  assign n4704 = {n4703, n4700, n4698};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\pmem_ctrl.vhd:97:10 */
  assign n4705 = program_counter_q[7:0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\pmem_ctrl.vhd:159:5 */
  always @*
    case (n4704)
      3'b100: n4706 = data_i;
      3'b010: n4706 = data_i;
      3'b001: n4706 = n4705;
      default: n4706 = n4705;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\pmem_ctrl.vhd:97:10 */
  assign n4707 = program_counter_q[11:8]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\pmem_ctrl.vhd:159:5 */
  always @*
    case (n4704)
      3'b100: n4708 = 4'b0011;
      3'b010: n4708 = n4707;
      3'b001: n4708 = n4707;
      default: n4708 = n4707;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\pmem_ctrl.vhd:202:51 */
  assign n4712 = program_counter_q[7:0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\pmem_ctrl.vhd:204:63 */
  assign n4713 = program_counter_q[11:8]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\pmem_ctrl.vhd:203:5 */
  assign n4715 = read_pch_i ? n4713 : 4'b1111;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\pmem_ctrl.vhd:202:51 */
  assign n4716 = n4712[3:0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\pmem_ctrl.vhd:201:5 */
  assign n4717 = read_pcl_i ? n4716 : n4715;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\pmem_ctrl.vhd:202:51 */
  assign n4718 = n4712[7:4]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\pmem_ctrl.vhd:201:5 */
  assign n4720 = read_pcl_i ? n4718 : 4'b1111;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\pmem_ctrl.vhd:199:5 */
  assign n4721 = {n4720, n4717};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\pmem_ctrl.vhd:199:5 */
  assign n4722 = read_pmem_i ? pmem_data_i : n4721;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\pmem_ctrl.vhd:97:10 */
  assign n4725 = {n4708, n4706};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\pmem_ctrl.vhd:114:5 */
  assign n4726 = en_clk_i ? n4686 : program_counter_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\pmem_ctrl.vhd:114:5 */
  always @(posedge clk_i or posedge n4662)
    if (n4662)
      n4727 <= 12'b000000000000;
    else
      n4727 <= n4726;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\pmem_ctrl.vhd:114:5 */
  assign n4728 = n4688 ? pmem_addr_s : pmem_addr_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\pmem_ctrl.vhd:114:5 */
  always @(posedge clk_i or posedge n4662)
    if (n4662)
      n4729 <= 12'b000000000000;
    else
      n4729 <= n4728;
endmodule

module t48_p2_Brtl
  (input  clk_i,
   input  res_i,
   input  en_clk_i,
   input  xtal_i,
   input  xtal_en_i,
   input  [7:0] data_i,
   output [7:0] data_o,
   input  write_p2_i,
   input  write_exp_i,
   input  read_p2_i,
   input  read_reg_i,
   input  read_exp_i,
   input  output_pch_i,
   input  [3:0] pch_i,
   input  [7:0] p2_i,
   output [7:0] p2_o,
   output p2l_low_imp_o,
   output p2h_low_imp_o);
  wire [7:0] p2_q;
  wire l_low_imp_q;
  wire h_low_imp_q;
  wire en_clk_q;
  wire l_low_imp_del_q;
  wire h_low_imp_del_q;
  wire output_pch_q;
  wire n4561;
  wire [3:0] n4563;
  wire [3:0] n4564;
  wire [3:0] n4565;
  wire n4568;
  wire [3:0] n4569;
  wire [3:0] n4570;
  wire [3:0] n4571;
  wire [3:0] n4572;
  wire [3:0] n4573;
  wire n4575;
  wire n4579;
  wire [7:0] n4581;
  wire n4596;
  wire [3:0] n4598;
  wire [3:0] n4599;
  wire [3:0] n4600;
  wire n4601;
  wire n4602;
  wire n4603;
  wire n4606;
  wire n4607;
  wire n4610;
  wire [7:0] n4611;
  wire [3:0] n4634;
  wire [7:0] n4636;
  wire [7:0] n4637;
  wire [7:0] n4638;
  wire [7:0] n4640;
  wire [7:0] n4643;
  reg [7:0] n4644;
  wire [7:0] n4645;
  reg [7:0] n4646;
  wire n4647;
  reg n4648;
  wire n4649;
  reg n4650;
  wire n4651;
  reg n4652;
  wire n4653;
  reg n4654;
  wire n4655;
  reg n4656;
  wire n4657;
  reg n4658;
  assign data_o = n4640; //(module output)
  assign p2_o = n4644; //(module output)
  assign p2l_low_imp_o = l_low_imp_del_q; //(module output)
  assign p2h_low_imp_o = h_low_imp_del_q; //(module output)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p2.vhd:84:10 */
  assign p2_q = n4646; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p2.vhd:87:10 */
  assign l_low_imp_q = n4648; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p2.vhd:88:10 */
  assign h_low_imp_q = n4650; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p2.vhd:90:10 */
  assign en_clk_q = n4652; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p2.vhd:91:10 */
  assign l_low_imp_del_q = n4654; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p2.vhd:92:10 */
  assign h_low_imp_del_q = n4656; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p2.vhd:93:10 */
  assign output_pch_q = n4658; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p2.vhd:105:14 */
  assign n4561 = ~res_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p2.vhd:124:41 */
  assign n4563 = data_i[3:0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p2.vhd:84:10 */
  assign n4564 = p2_q[3:0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p2.vhd:122:9 */
  assign n4565 = write_exp_i ? n4563 : n4564;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p2.vhd:122:9 */
  assign n4568 = write_exp_i ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p2.vhd:48:8 */
  assign n4569 = data_i[3:0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p2.vhd:116:9 */
  assign n4570 = write_p2_i ? n4569 : n4565;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p2.vhd:48:8 */
  assign n4571 = data_i[7:4]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p2.vhd:84:10 */
  assign n4572 = p2_q[7:4]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p2.vhd:116:9 */
  assign n4573 = write_p2_i ? n4571 : n4572;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p2.vhd:116:9 */
  assign n4575 = write_p2_i ? 1'b1 : n4568;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p2.vhd:116:9 */
  assign n4579 = write_p2_i ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p2.vhd:111:7 */
  assign n4581 = {n4573, n4570};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p2.vhd:150:14 */
  assign n4596 = ~res_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p2.vhd:69:5 */
  assign n4598 = p2_q[3:0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p2.vhd:165:9 */
  assign n4599 = output_pch_i ? pch_i : n4598;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p2.vhd:69:5 */
  assign n4600 = p2_q[7:4]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p2.vhd:174:26 */
  assign n4601 = output_pch_q ^ output_pch_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p2.vhd:174:44 */
  assign n4602 = n4601 | l_low_imp_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p2.vhd:173:21 */
  assign n4603 = n4602 & en_clk_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p2.vhd:173:9 */
  assign n4606 = n4603 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p2.vhd:184:21 */
  assign n4607 = h_low_imp_q & en_clk_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p2.vhd:184:9 */
  assign n4610 = n4607 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p2.vhd:158:7 */
  assign n4611 = {n4600, n4599};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p2.vhd:216:32 */
  assign n4634 = p2_i[3:0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p2.vhd:216:26 */
  assign n4636 = {4'b0000, n4634};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p2.vhd:215:7 */
  assign n4637 = read_exp_i ? n4636 : p2_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p2.vhd:213:7 */
  assign n4638 = read_reg_i ? p2_q : n4637;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p2.vhd:212:5 */
  assign n4640 = read_p2_i ? n4638 : 8'b11111111;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p2.vhd:157:5 */
  assign n4643 = xtal_en_i ? n4611 : n4644;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p2.vhd:157:5 */
  always @(posedge xtal_i or posedge n4596)
    if (n4596)
      n4644 <= 8'b11111111;
    else
      n4644 <= n4643;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p2.vhd:110:5 */
  assign n4645 = en_clk_i ? n4581 : p2_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p2.vhd:110:5 */
  always @(posedge clk_i or posedge n4561)
    if (n4561)
      n4646 <= 8'b11111111;
    else
      n4646 <= n4645;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p2.vhd:110:5 */
  assign n4647 = en_clk_i ? n4575 : l_low_imp_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p2.vhd:110:5 */
  always @(posedge clk_i or posedge n4561)
    if (n4561)
      n4648 <= 1'b0;
    else
      n4648 <= n4647;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p2.vhd:110:5 */
  assign n4649 = en_clk_i ? n4579 : h_low_imp_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p2.vhd:110:5 */
  always @(posedge clk_i or posedge n4561)
    if (n4561)
      n4650 <= 1'b0;
    else
      n4650 <= n4649;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p2.vhd:157:5 */
  assign n4651 = xtal_en_i ? en_clk_i : en_clk_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p2.vhd:157:5 */
  always @(posedge xtal_i or posedge n4596)
    if (n4596)
      n4652 <= 1'b0;
    else
      n4652 <= n4651;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p2.vhd:157:5 */
  assign n4653 = xtal_en_i ? n4606 : l_low_imp_del_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p2.vhd:157:5 */
  always @(posedge xtal_i or posedge n4596)
    if (n4596)
      n4654 <= 1'b0;
    else
      n4654 <= n4653;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p2.vhd:157:5 */
  assign n4655 = xtal_en_i ? n4610 : h_low_imp_del_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p2.vhd:157:5 */
  always @(posedge xtal_i or posedge n4596)
    if (n4596)
      n4656 <= 1'b0;
    else
      n4656 <= n4655;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p2.vhd:157:5 */
  assign n4657 = xtal_en_i ? output_pch_i : output_pch_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p2.vhd:157:5 */
  always @(posedge xtal_i or posedge n4596)
    if (n4596)
      n4658 <= 1'b0;
    else
      n4658 <= n4657;
endmodule

module t48_p1_Brtl
  (input  clk_i,
   input  res_i,
   input  en_clk_i,
   input  [7:0] data_i,
   output [7:0] data_o,
   input  write_p1_i,
   input  read_p1_i,
   input  read_reg_i,
   input  [7:0] p1_i,
   output [7:0] p1_o,
   output p1_low_imp_o);
  wire [7:0] p1_q;
  wire low_imp_q;
  wire n4531;
  wire n4536;
  wire n4537;
  wire [7:0] n4547;
  wire [7:0] n4549;
  wire [7:0] n4552;
  reg [7:0] n4553;
  wire n4554;
  reg n4555;
  assign data_o = n4549; //(module output)
  assign p1_o = p1_q; //(module output)
  assign p1_low_imp_o = low_imp_q; //(module output)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p1.vhd:76:10 */
  assign p1_q = n4553; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p1.vhd:79:10 */
  assign low_imp_q = n4555; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p1.vhd:91:14 */
  assign n4531 = ~res_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p1.vhd:98:9 */
  assign n4536 = write_p1_i ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p1.vhd:96:7 */
  assign n4537 = write_p1_i & en_clk_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p1.vhd:128:7 */
  assign n4547 = read_reg_i ? p1_q : p1_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p1.vhd:127:5 */
  assign n4549 = read_p1_i ? n4547 : 8'b11111111;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p1.vhd:95:5 */
  assign n4552 = n4537 ? data_i : p1_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p1.vhd:95:5 */
  always @(posedge clk_i or posedge n4531)
    if (n4531)
      n4553 <= 8'b11111111;
    else
      n4553 <= n4552;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p1.vhd:95:5 */
  assign n4554 = en_clk_i ? n4536 : low_imp_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\p1.vhd:95:5 */
  always @(posedge clk_i or posedge n4531)
    if (n4531)
      n4555 <= 1'b0;
    else
      n4555 <= n4554;
endmodule

module t48_timer_Brtl_4
  (input  clk_i,
   input  res_i,
   input  en_clk_i,
   input  t1_i,
   input  [2:0] clk_mstate_i,
   input  [7:0] data_i,
   output [7:0] data_o,
   input  read_timer_i,
   input  write_timer_i,
   input  start_t_i,
   input  start_cnt_i,
   input  stop_tcnt_i,
   output overflow_o);
  wire [7:0] counter_q;
  wire overflow_q;
  wire increment_s;
  wire [1:0] inc_sel_q;
  wire t1_q;
  wire t1_inc_s;
  wire [4:0] prescaler_q;
  wire pre_inc_s;
  wire n4417;
  wire n4419;
  wire n4421;
  wire n4422;
  wire n4423;
  wire n4426;
  wire n4428;
  wire n4432;
  wire n4434;
  wire n4435;
  wire n4438;
  wire n4440;
  wire n4442;
  wire [2:0] n4443;
  reg n4446;
  wire n4450;
  wire [7:0] n4453;
  wire n4455;
  wire n4458;
  wire [7:0] n4459;
  wire n4461;
  wire [7:0] n4462;
  wire n4464;
  wire n4467;
  wire n4469;
  wire n4471;
  wire n4474;
  wire [4:0] n4476;
  wire [4:0] n4477;
  wire [4:0] n4479;
  wire [1:0] n4481;
  wire [1:0] n4483;
  wire [1:0] n4485;
  wire n4489;
  wire [7:0] n4507;
  wire n4516;
  wire [7:0] n4517;
  reg [7:0] n4518;
  wire n4519;
  reg n4520;
  wire [1:0] n4521;
  reg [1:0] n4522;
  wire n4523;
  reg n4524;
  wire [4:0] n4525;
  reg [4:0] n4526;
  assign data_o = n4507; //(module output)
  assign overflow_o = n4516; //(module output)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\timer.vhd:84:10 */
  assign counter_q = n4518; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\timer.vhd:85:10 */
  assign overflow_q = n4520; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\timer.vhd:89:10 */
  assign increment_s = n4446; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\timer.vhd:90:10 */
  assign inc_sel_q = n4522; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\timer.vhd:93:10 */
  assign t1_q = n4524; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\timer.vhd:94:10 */
  assign t1_inc_s = n4428; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\timer.vhd:97:10 */
  assign prescaler_q = n4526; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\timer.vhd:98:10 */
  assign pre_inc_s = n4435; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\timer.vhd:129:48 */
  assign n4417 = clk_mstate_i == 3'b011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\timer.vhd:129:31 */
  assign n4419 = n4417 & 1'b1;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\timer.vhd:128:59 */
  assign n4421 = 1'b0 | n4419;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\timer.vhd:131:30 */
  assign n4422 = ~t1_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\timer.vhd:131:21 */
  assign n4423 = n4422 & t1_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\timer.vhd:131:7 */
  assign n4426 = n4423 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\timer.vhd:128:5 */
  assign n4428 = n4421 ? n4426 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\timer.vhd:141:29 */
  assign n4432 = clk_mstate_i == 3'b011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\timer.vhd:141:55 */
  assign n4434 = prescaler_q == 5'b11111;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\timer.vhd:141:39 */
  assign n4435 = n4434 & n4432;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\timer.vhd:158:7 */
  assign n4438 = inc_sel_q == 2'b00;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\timer.vhd:160:7 */
  assign n4440 = inc_sel_q == 2'b01;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\timer.vhd:162:7 */
  assign n4442 = inc_sel_q == 2'b10;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\timer.vhd:157:5 */
  assign n4443 = {n4442, n4440, n4438};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\timer.vhd:157:5 */
  always @*
    case (n4443)
      3'b100: n4446 = t1_inc_s;
      3'b010: n4446 = pre_inc_s;
      3'b001: n4446 = 1'b0;
      default: n4446 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\timer.vhd:181:14 */
  assign n4450 = ~res_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\timer.vhd:198:37 */
  assign n4453 = counter_q + 8'b00000001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\timer.vhd:200:24 */
  assign n4455 = counter_q == 8'b11111111;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\timer.vhd:200:11 */
  assign n4458 = n4455 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\timer.vhd:197:9 */
  assign n4459 = increment_s ? n4453 : counter_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\timer.vhd:197:9 */
  assign n4461 = increment_s ? n4458 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\timer.vhd:194:9 */
  assign n4462 = write_timer_i ? data_i : n4459;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\timer.vhd:194:9 */
  assign n4464 = write_timer_i ? 1'b0 : n4461;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\timer.vhd:208:52 */
  assign n4467 = clk_mstate_i == 3'b011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\timer.vhd:208:35 */
  assign n4469 = n4467 & 1'b1;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\timer.vhd:207:63 */
  assign n4471 = 1'b0 | n4469;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\timer.vhd:216:28 */
  assign n4474 = clk_mstate_i == 3'b010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\timer.vhd:217:39 */
  assign n4476 = prescaler_q + 5'b00001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\timer.vhd:216:9 */
  assign n4477 = n4474 ? n4476 : prescaler_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\timer.vhd:213:9 */
  assign n4479 = start_t_i ? 5'b00000 : n4477;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\timer.vhd:226:9 */
  assign n4481 = stop_tcnt_i ? 2'b00 : inc_sel_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\timer.vhd:224:9 */
  assign n4483 = start_cnt_i ? 2'b10 : n4481;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\timer.vhd:222:9 */
  assign n4485 = start_t_i ? 2'b01 : n4483;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\timer.vhd:189:7 */
  assign n4489 = n4471 & en_clk_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\timer.vhd:243:17 */
  assign n4507 = read_timer_i ? counter_q : 8'b11111111;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\t48_pack-p.vhd:64:5 */
  assign n4516 = overflow_q ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\timer.vhd:188:5 */
  assign n4517 = en_clk_i ? n4462 : counter_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\timer.vhd:188:5 */
  always @(posedge clk_i or posedge n4450)
    if (n4450)
      n4518 <= 8'b00000000;
    else
      n4518 <= n4517;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\timer.vhd:188:5 */
  assign n4519 = en_clk_i ? n4464 : overflow_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\timer.vhd:188:5 */
  always @(posedge clk_i or posedge n4450)
    if (n4450)
      n4520 <= 1'b0;
    else
      n4520 <= n4519;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\timer.vhd:188:5 */
  assign n4521 = en_clk_i ? n4485 : inc_sel_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\timer.vhd:188:5 */
  always @(posedge clk_i or posedge n4450)
    if (n4450)
      n4522 <= 2'b00;
    else
      n4522 <= n4521;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\timer.vhd:188:5 */
  assign n4523 = n4489 ? t1_i : t1_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\timer.vhd:188:5 */
  always @(posedge clk_i or posedge n4450)
    if (n4450)
      n4524 <= 1'b0;
    else
      n4524 <= n4523;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\timer.vhd:188:5 */
  assign n4525 = en_clk_i ? n4479 : prescaler_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\timer.vhd:188:5 */
  always @(posedge clk_i or posedge n4450)
    if (n4450)
      n4526 <= 5'b00000;
    else
      n4526 <= n4525;
endmodule

module t48_dmem_ctrl_Brtl
  (input  clk_i,
   input  res_i,
   input  en_clk_i,
   input  [7:0] data_i,
   input  write_dmem_addr_i,
   input  write_dmem_i,
   input  read_dmem_i,
   input  [1:0] addr_type_i,
   input  bank_select_i,
   output [7:0] data_o,
   input  [7:0] dmem_data_i,
   output [7:0] dmem_addr_o,
   output dmem_we_o,
   output [7:0] dmem_data_o);
  wire [7:0] dmem_addr_s;
  wire [7:0] dmem_addr_q;
  wire n4334;
  wire [2:0] n4335;
  localparam [7:0] n4336 = 8'b00000000;
  wire [1:0] n4339;
  wire [1:0] n4340;
  wire [2:0] n4341;
  wire n4343;
  wire [2:0] n4344;
  wire [5:0] n4347;
  wire [5:0] n4349;
  localparam [7:0] n4350 = 8'b00000000;
  wire [1:0] n4351;
  wire n4353;
  wire n4356;
  wire [3:0] n4357;
  wire n4358;
  wire n4359;
  wire n4360;
  wire n4361;
  reg n4362;
  wire [1:0] n4363;
  wire [1:0] n4364;
  wire [1:0] n4365;
  wire [1:0] n4366;
  reg [1:0] n4367;
  wire [1:0] n4368;
  wire [1:0] n4369;
  wire [1:0] n4370;
  reg [1:0] n4371;
  wire n4372;
  wire n4373;
  wire n4374;
  wire n4375;
  reg n4376;
  wire [1:0] n4377;
  wire [1:0] n4378;
  wire [1:0] n4379;
  reg [1:0] n4380;
  wire n4390;
  wire n4393;
  wire n4398;
  wire [7:0] n4399;
  wire [7:0] n4400;
  wire n4409;
  wire [7:0] n4410;
  wire [7:0] n4411;
  reg [7:0] n4412;
  assign data_o = n4400; //(module output)
  assign dmem_addr_o = n4399; //(module output)
  assign dmem_we_o = n4409; //(module output)
  assign dmem_data_o = data_i; //(module output)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\dmem_ctrl.vhd:86:10 */
  assign dmem_addr_s = n4410; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\dmem_ctrl.vhd:87:10 */
  assign dmem_addr_q = n4412; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\dmem_ctrl.vhd:107:7 */
  assign n4334 = addr_type_i == 2'b00;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\dmem_ctrl.vhd:112:44 */
  assign n4335 = data_i[2:0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\dmem_ctrl.vhd:86:10 */
  assign n4339 = n4336[4:3]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\dmem_ctrl.vhd:114:9 */
  assign n4340 = bank_select_i ? 2'b11 : n4339;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\dmem_ctrl.vhd:86:10 */
  assign n4341 = n4336[7:5]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\dmem_ctrl.vhd:110:7 */
  assign n4343 = addr_type_i == 2'b01;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\dmem_ctrl.vhd:121:53 */
  assign n4344 = data_i[2:0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\dmem_ctrl.vhd:100:14 */
  assign n4347 = {2'b00, n4344, 1'b0};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\dmem_ctrl.vhd:123:51 */
  assign n4349 = n4347 + 6'b001000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\dmem_ctrl.vhd:86:10 */
  assign n4351 = n4350[7:6]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\dmem_ctrl.vhd:119:7 */
  assign n4353 = addr_type_i == 2'b10;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\dmem_ctrl.vhd:128:7 */
  assign n4356 = addr_type_i == 2'b11;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\dmem_ctrl.vhd:106:5 */
  assign n4357 = {n4356, n4353, n4343, n4334};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\dmem_ctrl.vhd:49:8 */
  assign n4358 = data_i[0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\dmem_ctrl.vhd:112:44 */
  assign n4359 = n4335[0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\dmem_ctrl.vhd:123:51 */
  assign n4360 = n4349[0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\dmem_ctrl.vhd:86:10 */
  assign n4361 = dmem_addr_q[0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\dmem_ctrl.vhd:106:5 */
  always @*
    case (n4357)
      4'b1000: n4362 = 1'b1;
      4'b0100: n4362 = n4360;
      4'b0010: n4362 = n4359;
      4'b0001: n4362 = n4358;
      default: n4362 = n4361;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\dmem_ctrl.vhd:49:8 */
  assign n4363 = data_i[2:1]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\dmem_ctrl.vhd:112:44 */
  assign n4364 = n4335[2:1]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\dmem_ctrl.vhd:123:51 */
  assign n4365 = n4349[2:1]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\dmem_ctrl.vhd:86:10 */
  assign n4366 = dmem_addr_q[2:1]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\dmem_ctrl.vhd:106:5 */
  always @*
    case (n4357)
      4'b1000: n4367 = n4366;
      4'b0100: n4367 = n4365;
      4'b0010: n4367 = n4364;
      4'b0001: n4367 = n4363;
      default: n4367 = n4366;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\dmem_ctrl.vhd:49:8 */
  assign n4368 = data_i[4:3]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\dmem_ctrl.vhd:123:51 */
  assign n4369 = n4349[4:3]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\dmem_ctrl.vhd:86:10 */
  assign n4370 = dmem_addr_q[4:3]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\dmem_ctrl.vhd:106:5 */
  always @*
    case (n4357)
      4'b1000: n4371 = n4370;
      4'b0100: n4371 = n4369;
      4'b0010: n4371 = n4340;
      4'b0001: n4371 = n4368;
      default: n4371 = n4370;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\dmem_ctrl.vhd:49:8 */
  assign n4372 = data_i[5]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\dmem_ctrl.vhd:86:10 */
  assign n4373 = n4341[0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\dmem_ctrl.vhd:123:51 */
  assign n4374 = n4349[5]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\dmem_ctrl.vhd:86:10 */
  assign n4375 = dmem_addr_q[5]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\dmem_ctrl.vhd:106:5 */
  always @*
    case (n4357)
      4'b1000: n4376 = n4375;
      4'b0100: n4376 = n4374;
      4'b0010: n4376 = n4373;
      4'b0001: n4376 = n4372;
      default: n4376 = n4375;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\dmem_ctrl.vhd:49:8 */
  assign n4377 = data_i[7:6]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\dmem_ctrl.vhd:86:10 */
  assign n4378 = n4341[2:1]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\dmem_ctrl.vhd:86:10 */
  assign n4379 = dmem_addr_q[7:6]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\dmem_ctrl.vhd:106:5 */
  always @*
    case (n4357)
      4'b1000: n4380 = n4379;
      4'b0100: n4380 = n4351;
      4'b0010: n4380 = n4378;
      4'b0001: n4380 = n4377;
      default: n4380 = n4379;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\dmem_ctrl.vhd:160:14 */
  assign n4390 = ~res_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\dmem_ctrl.vhd:164:7 */
  assign n4393 = write_dmem_addr_i & en_clk_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\dmem_ctrl.vhd:183:41 */
  assign n4398 = en_clk_i & write_dmem_addr_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\dmem_ctrl.vhd:183:18 */
  assign n4399 = n4398 ? dmem_addr_s : dmem_addr_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\dmem_ctrl.vhd:191:18 */
  assign n4400 = read_dmem_i ? dmem_data_i : 8'b11111111;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\t48_pack-p.vhd:64:5 */
  assign n4409 = write_dmem_i ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\dmem_ctrl.vhd:86:10 */
  assign n4410 = {n4380, n4376, n4371, n4367, n4362};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\dmem_ctrl.vhd:163:5 */
  assign n4411 = n4393 ? dmem_addr_s : dmem_addr_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\dmem_ctrl.vhd:163:5 */
  always @(posedge clk_i or posedge n4390)
    if (n4390)
      n4412 <= 8'b00000000;
    else
      n4412 <= n4411;
endmodule

module t48_decoder_Brtl_1_0_0_0_0
  (input  clk_i,
   input  res_i,
   input  en_clk_i,
   input  xtal_i,
   input  xtal_en_i,
   input  ea_i,
   input  ale_i,
   input  int_n_i,
   output t0_dir_o,
   input  [7:0] data_i,
   output [7:0] data_o,
   output alu_write_accu_o,
   output alu_write_shadow_o,
   output alu_write_temp_reg_o,
   output alu_read_alu_o,
   output bus_write_bus_o,
   output bus_read_bus_o,
   input  bus_set_f1_i,
   input  bus_clear_f1_i,
   output bus_ibf_int_o,
   output bus_en_dma_o,
   output bus_en_flags_o,
   output bus_write_sts_o,
   output dm_write_dmem_addr_o,
   output dm_write_dmem_o,
   output dm_read_dmem_o,
   output p0_write_p0_o,
   output p0_read_p0_o,
   output p1_write_p1_o,
   output p1_read_p1_o,
   output p2_write_p2_o,
   output p2_write_exp_o,
   output p2_read_p2_o,
   output p2_read_exp_o,
   output pm_write_pcl_o,
   output pm_read_pcl_o,
   output pm_write_pch_o,
   output pm_read_pch_o,
   output pm_read_pmem_o,
   output psw_read_psw_o,
   output psw_read_sp_o,
   output psw_write_psw_o,
   output psw_write_sp_o,
   input  alu_carry_i,
   output [3:0] alu_op_o,
   output alu_use_carry_o,
   output alu_da_high_o,
   output alu_accu_low_o,
   output alu_p06_temp_reg_o,
   output alu_p60_temp_reg_o,
   input  alu_da_overflow_i,
   output bus_output_pcl_o,
   output bus_bidir_bus_o,
   output clk_multi_cycle_o,
   output clk_assert_psen_o,
   output clk_assert_prog_o,
   output clk_assert_rd_o,
   output clk_assert_wr_o,
   input  [2:0] clk_mstate_i,
   input  clk_second_cycle_i,
   output cnd_compute_take_o,
   output [3:0] cnd_branch_cond_o,
   input  cnd_take_branch_i,
   output [2:0] cnd_comp_value_o,
   output cnd_f1_o,
   output cnd_tf_o,
   output [1:0] dm_addr_type_o,
   output p1_read_reg_o,
   output p2_read_reg_o,
   output p2_output_pch_o,
   output pm_inc_pc_o,
   output pm_write_pmem_addr_o,
   output [1:0] pm_addr_type_o,
   output psw_special_data_o,
   input  psw_carry_i,
   input  psw_aux_carry_i,
   input  psw_f0_i,
   output psw_inc_stackp_o,
   output psw_dec_stackp_o,
   output psw_write_carry_o,
   output psw_write_aux_carry_o,
   output psw_write_f0_o,
   output psw_write_bs_o,
   output tim_read_timer_o,
   output tim_write_timer_o,
   output tim_start_t_o,
   output tim_start_cnt_o,
   output tim_stop_tcnt_o,
   input  tim_overflow_i,
   output adc_sel_an0_o,
   output adc_sel_an1_o,
   output adc_read_adc_o);
  wire opc_multi_cycle_s;
  wire opc_read_bus_s;
  wire opc_inj_int_s;
  wire [7:0] opc_opcode_q;
  wire [6:0] opc_mnemonic_s;
  wire last_cycle_s;
  wire assert_psen_s;
  wire branch_taken_s;
  wire branch_taken_q;
  wire pm_inc_pc_s;
  wire pm_write_pmem_addr_s;
  wire add_inc_pc_s;
  wire add_write_pmem_addr_s;
  wire clear_f1_s;
  wire cpl_f1_s;
  wire f1_q;
  wire clear_mb_s;
  wire set_mb_s;
  wire mb_q;
  wire ent0_clk_s;
  wire t0_dir_q;
  wire [7:0] data_s;
  wire read_dec_s;
  wire tf_s;
  wire bus_read_bus_s;
  wire add_read_bus_s;
  wire dm_write_dmem_s;
  wire p2_output_exp_s;
  wire movx_first_cycle_s;
  wire jtf_executed_s;
  wire en_tcnti_s;
  wire dis_tcnti_s;
  wire en_i_s;
  wire dis_i_s;
  wire tim_int_s;
  wire retr_executed_s;
  wire int_executed_s;
  wire int_pending_s;
  wire int_in_progress_s;
  wire [7:0] mnemonic_rec_s;
  wire [6:0] mnemonic_q;
  wire n894;
  wire n896;
  wire n898;
  wire n900;
  wire n902;
  wire n904;
  wire n905;
  wire n907;
  wire n908;
  wire n910;
  wire n911;
  wire n913;
  wire n915;
  wire n917;
  wire n919;
  wire n920;
  wire [7:0] n921;
  reg [6:0] n931;
  reg n940;
  wire n943;
  wire n953;
  wire n955;
  wire n956;
  wire n958;
  wire n960;
  wire n961;
  wire n963;
  wire n965;
  wire n966;
  wire n968;
  wire n970;
  wire n971;
  wire n973;
  wire n974;
  wire n976;
  wire n977;
  wire n979;
  wire n980;
  wire n982;
  wire n983;
  wire n985;
  wire n986;
  wire n988;
  wire n989;
  wire n991;
  wire n993;
  wire n994;
  wire n996;
  wire n998;
  wire n999;
  wire n1001;
  wire n1003;
  wire n1004;
  wire n1006;
  wire n1007;
  wire n1009;
  wire n1010;
  wire n1012;
  wire n1013;
  wire n1015;
  wire n1016;
  wire n1018;
  wire n1019;
  wire n1021;
  wire n1022;
  wire n1024;
  wire n1026;
  wire n1027;
  wire n1029;
  wire n1031;
  wire n1032;
  wire n1034;
  wire n1035;
  wire n1037;
  wire n1038;
  wire n1040;
  wire n1042;
  wire n1044;
  wire n1046;
  wire n1048;
  wire n1049;
  wire n1051;
  wire n1053;
  wire n1055;
  wire n1056;
  wire [14:0] n1057;
  reg [6:0] n1074;
  reg n1084;
  wire n1087;
  wire n1097;
  wire n1099;
  wire n1100;
  wire n1102;
  wire n1103;
  wire n1105;
  wire n1106;
  wire n1108;
  wire n1109;
  wire n1111;
  wire n1112;
  wire n1114;
  wire n1115;
  wire n1117;
  wire n1118;
  wire n1120;
  wire n1121;
  wire n1123;
  wire n1124;
  wire n1126;
  wire n1127;
  wire n1129;
  wire n1130;
  wire n1132;
  wire n1133;
  wire n1135;
  wire n1136;
  wire n1138;
  wire n1139;
  wire n1141;
  wire n1142;
  wire n1144;
  wire n1145;
  wire n1147;
  wire n1148;
  wire n1150;
  wire n1151;
  wire n1153;
  wire n1154;
  wire n1156;
  wire n1158;
  wire n1159;
  wire n1161;
  wire n1163;
  wire n1164;
  wire n1166;
  wire n1167;
  wire n1169;
  wire n1170;
  wire n1172;
  wire n1173;
  wire n1175;
  wire n1176;
  wire n1178;
  wire n1179;
  wire n1181;
  wire n1182;
  wire n1184;
  wire n1185;
  wire n1187;
  wire n1188;
  wire n1190;
  wire n1192;
  wire n1194;
  wire n1195;
  wire n1197;
  wire n1198;
  wire n1200;
  wire n1201;
  wire n1203;
  wire n1204;
  wire n1206;
  wire n1207;
  wire n1209;
  wire n1210;
  wire n1212;
  wire n1213;
  wire n1215;
  wire n1217;
  wire n1219;
  wire n1221;
  wire n1223;
  wire n1225;
  wire n1227;
  wire n1229;
  wire n1230;
  wire n1232;
  wire n1233;
  wire n1235;
  wire n1236;
  wire n1238;
  wire n1239;
  wire n1241;
  wire n1242;
  wire n1244;
  wire n1245;
  wire n1247;
  wire n1248;
  wire n1250;
  wire n1252;
  wire n1253;
  wire n1255;
  wire n1257;
  wire n1258;
  wire n1260;
  wire n1261;
  wire n1263;
  wire n1264;
  wire n1266;
  wire n1267;
  wire n1269;
  wire n1270;
  wire n1272;
  wire n1273;
  wire n1275;
  wire n1276;
  wire n1278;
  wire n1279;
  wire n1281;
  wire n1282;
  wire n1284;
  wire n1285;
  wire n1287;
  wire n1289;
  wire n1290;
  wire n1292;
  wire n1294;
  wire n1295;
  wire n1297;
  wire n1298;
  wire n1300;
  wire n1301;
  wire n1303;
  wire n1304;
  wire n1306;
  wire n1307;
  wire n1309;
  wire n1310;
  wire n1312;
  wire n1313;
  wire n1315;
  wire n1317;
  wire n1319;
  wire n1321;
  wire n1322;
  wire n1324;
  wire n1326;
  wire n1328;
  wire n1329;
  wire n1331;
  wire n1332;
  wire n1334;
  wire n1335;
  wire n1337;
  wire n1338;
  wire n1340;
  wire n1341;
  wire n1343;
  wire n1344;
  wire n1346;
  wire n1347;
  wire n1349;
  wire n1350;
  wire n1352;
  wire n1353;
  wire n1355;
  wire n1357;
  wire n1358;
  wire n1360;
  wire n1361;
  wire n1363;
  wire n1364;
  wire n1366;
  wire n1367;
  wire n1369;
  wire n1370;
  wire n1372;
  wire n1373;
  wire n1375;
  wire n1376;
  wire n1378;
  wire n1379;
  wire n1381;
  wire n1382;
  wire n1384;
  wire n1386;
  wire n1387;
  wire n1389;
  wire n1390;
  wire n1392;
  wire n1393;
  wire n1395;
  wire n1396;
  wire n1398;
  wire n1399;
  wire n1401;
  wire n1402;
  wire n1404;
  wire n1405;
  wire n1407;
  wire n1408;
  wire n1410;
  wire n1411;
  wire n1413;
  wire n1415;
  wire n1416;
  wire n1418;
  wire n1420;
  wire n1421;
  wire n1423;
  wire n1424;
  wire n1426;
  wire n1427;
  wire n1429;
  wire n1431;
  wire n1433;
  wire n1435;
  wire n1436;
  wire n1438;
  wire n1439;
  wire n1441;
  wire n1442;
  wire n1444;
  wire n1445;
  wire n1447;
  wire n1448;
  wire n1450;
  wire n1451;
  wire n1453;
  wire n1454;
  wire n1456;
  wire n1457;
  wire n1459;
  wire n1460;
  wire n1462;
  wire n1464;
  wire n1466;
  wire n1467;
  wire n1469;
  wire n1470;
  wire n1472;
  wire n1473;
  wire n1475;
  wire n1476;
  wire n1478;
  wire n1479;
  wire n1481;
  wire n1482;
  wire n1484;
  wire n1485;
  wire n1487;
  wire n1488;
  wire n1490;
  wire n1491;
  wire n1493;
  wire n1494;
  wire n1496;
  wire n1497;
  wire n1499;
  wire n1501;
  wire n1502;
  wire n1504;
  wire n1506;
  wire n1508;
  wire n1509;
  wire n1511;
  wire n1513;
  wire n1514;
  wire n1516;
  wire n1518;
  wire n1520;
  wire n1521;
  wire n1523;
  wire n1525;
  wire n1527;
  wire n1528;
  wire n1530;
  wire n1531;
  wire n1533;
  wire n1534;
  wire n1536;
  wire n1537;
  wire n1539;
  wire n1540;
  wire n1542;
  wire n1543;
  wire n1545;
  wire n1546;
  wire n1548;
  wire n1549;
  wire n1551;
  wire n1552;
  wire n1554;
  wire n1555;
  wire n1557;
  wire n1558;
  wire n1560;
  wire n1562;
  wire n1563;
  wire n1565;
  wire n1566;
  wire n1568;
  wire n1569;
  wire n1571;
  wire n1572;
  wire n1574;
  wire n1575;
  wire n1577;
  wire n1578;
  wire n1580;
  wire n1581;
  wire n1583;
  wire n1584;
  wire n1586;
  wire n1587;
  wire n1589;
  wire [39:0] n1590;
  reg [6:0] n1632;
  reg n1654;
  wire [7:0] n1658;
  wire [7:0] n1659;
  wire [7:0] n1660;
  wire [7:0] n1662;
  wire [7:0] n1663;
  wire n1666;
  wire [6:0] n1668;
  wire [7:0] n1670;
  wire [6:0] n1671;
  wire [7:0] n1672;
  wire [6:0] n1673;
  wire n1683;
  wire [6:0] n1685;
  wire [6:0] n1686;
  wire \int_b.ext_int_o ;
  wire n1691;
  wire n1692;
  wire n1693;
  wire n1696;
  wire n1697;
  wire n1698;
  wire n1699;
  wire n1700;
  wire n1703;
  wire n1704;
  wire n1707;
  wire n1709;
  wire n1712;
  wire n1714;
  wire n1716;
  wire n1718;
  wire n1720;
  wire n1721;
  wire n1722;
  wire n1725;
  wire n1728;
  wire n1730;
  wire n1732;
  wire n1734;
  wire n1735;
  wire n1736;
  wire n1737;
  wire n1738;
  wire n1741;
  wire n1743;
  wire n1746;
  wire n1748;
  wire n1749;
  wire n1750;
  wire n1751;
  wire n1752;
  wire n1755;
  wire n1758;
  wire n1761;
  wire n1763;
  wire n1764;
  wire n1765;
  wire n1766;
  wire n1767;
  wire n1768;
  wire n1769;
  wire n1772;
  wire n1774;
  wire [4:0] n1775;
  reg n1777;
  reg n1780;
  reg n1783;
  reg n1786;
  reg n1789;
  reg n1792;
  reg n1795;
  reg n1798;
  reg n1801;
  wire n1808;
  wire n1809;
  wire n1811;
  wire n1812;
  wire n1813;
  wire [2:0] n1814;
  wire n1815;
  wire [2:0] n1817;
  wire [2:0] n1818;
  localparam [7:0] n1819 = 8'b00000000;
  wire [4:0] n1820;
  wire n1823;
  wire [7:0] n1825;
  wire [7:0] n1827;
  wire n1831;
  wire n1833;
  wire n1834;
  wire n1836;
  wire n1843;
  wire n1846;
  wire [1:0] n1849;
  wire n1851;
  wire n1856;
  wire n1860;
  wire n1863;
  wire n1865;
  wire [2:0] n1866;
  reg n1869;
  reg n1872;
  reg n1875;
  reg n1876;
  reg n1879;
  reg [3:0] n1882;
  reg n1884;
  reg [1:0] n1886;
  reg n1888;
  reg n1891;
  reg n1894;
  wire n1896;
  wire n1898;
  wire n1902;
  wire n1905;
  wire n1907;
  wire [1:0] n1908;
  reg n1911;
  reg n1914;
  reg n1917;
  reg [3:0] n1920;
  reg n1922;
  reg n1924;
  reg n1927;
  reg n1930;
  wire n1932;
  wire n1934;
  wire n1936;
  wire [3:0] n1938;
  wire n1940;
  wire n1942;
  wire n1944;
  wire n1946;
  wire n1948;
  wire n1949;
  wire n1950;
  wire n1952;
  wire n1959;
  wire n1962;
  wire [1:0] n1965;
  wire n1967;
  wire n1972;
  wire n1977;
  wire [2:0] n1978;
  reg n1981;
  reg n1984;
  reg n1987;
  reg n1988;
  reg n1991;
  reg [3:0] n1994;
  reg [1:0] n1996;
  wire n1998;
  wire n2000;
  wire n2005;
  wire [1:0] n2006;
  reg n2009;
  reg n2012;
  reg n2015;
  reg [3:0] n2018;
  wire n2020;
  wire n2022;
  wire n2024;
  wire [3:0] n2026;
  wire n2028;
  wire n2029;
  wire n2031;
  wire [1:0] n2032;
  wire n2034;
  wire n2035;
  wire n2036;
  wire n2039;
  wire n2042;
  wire n2045;
  wire n2048;
  wire n2050;
  wire n2052;
  wire n2054;
  wire n2056;
  wire n2059;
  wire n2062;
  wire n2064;
  wire n2066;
  wire n2068;
  wire n2070;
  wire n2072;
  wire n2074;
  wire n2076;
  wire [1:0] n2077;
  wire n2079;
  wire n2080;
  wire n2081;
  wire n2084;
  wire n2087;
  wire n2090;
  wire n2092;
  wire n2094;
  wire n2096;
  wire [2:0] n2097;
  reg n2101;
  reg n2105;
  reg n2107;
  reg n2109;
  reg n2111;
  reg [3:0] n2114;
  wire n2116;
  wire n2118;
  wire n2120;
  wire n2122;
  wire n2124;
  wire n2126;
  wire n2128;
  wire n2130;
  wire [3:0] n2132;
  wire n2134;
  wire n2136;
  wire n2138;
  wire n2140;
  wire n2141;
  wire n2142;
  wire n2144;
  wire n2147;
  wire n2149;
  wire n2151;
  wire n2153;
  wire [2:0] n2154;
  reg n2157;
  reg n2160;
  reg n2163;
  reg n2166;
  reg n2169;
  reg [1:0] n2173;
  reg n2176;
  reg n2178;
  reg n2182;
  localparam [7:0] n2184 = 8'b00000000;
  wire n2189;
  wire n2190;
  wire n2191;
  wire [4:0] n2192;
  wire n2194;
  wire [7:0] n2195;
  wire [7:0] n2196;
  wire n2198;
  wire n2200;
  wire n2201;
  wire [4:0] n2203;
  wire [2:0] n2204;
  wire [7:0] n2205;
  wire [7:0] n2207;
  wire n2210;
  wire n2212;
  wire [1:0] n2213;
  reg n2215;
  reg n2218;
  reg n2221;
  reg n2224;
  reg [7:0] n2225;
  reg n2227;
  reg n2229;
  wire n2231;
  wire n2232;
  wire n2234;
  wire n2236;
  wire n2238;
  wire n2240;
  wire n2242;
  wire n2244;
  wire [1:0] n2246;
  wire n2248;
  wire n2250;
  wire n2252;
  wire [7:0] n2253;
  wire n2254;
  wire n2256;
  wire n2258;
  wire n2260;
  wire n2262;
  wire n2265;
  wire n2268;
  wire [3:0] n2271;
  wire n2273;
  wire n2275;
  wire n2278;
  wire n2280;
  wire n2282;
  wire n2283;
  wire n2284;
  wire n2287;
  wire n2290;
  wire n2292;
  wire n2294;
  wire n2296;
  wire n2298;
  wire n2301;
  wire n2304;
  wire [3:0] n2307;
  wire n2309;
  wire n2311;
  wire n2312;
  wire n2314;
  wire n2317;
  wire n2319;
  wire n2321;
  wire n2322;
  wire n2323;
  wire n2324;
  wire n2326;
  wire n2329;
  wire n2332;
  wire n2334;
  wire n2336;
  wire n2338;
  wire n2340;
  wire n2342;
  wire n2343;
  wire n2346;
  wire n2349;
  wire n2351;
  wire [3:0] n2354;
  wire n2356;
  wire n2358;
  wire [2:0] n2359;
  reg n2362;
  reg n2364;
  reg n2367;
  reg [3:0] n2369;
  reg n2373;
  reg n2376;
  reg n2379;
  reg n2381;
  reg n2384;
  wire n2386;
  wire n2387;
  wire n2390;
  wire n2393;
  wire n2395;
  wire n2396;
  wire n2397;
  wire n2400;
  wire n2403;
  wire n2405;
  wire [1:0] n2406;
  reg n2408;
  reg n2410;
  reg n2413;
  reg n2415;
  reg [3:0] n2418;
  reg n2420;
  wire n2422;
  wire n2424;
  wire n2425;
  wire n2428;
  wire n2431;
  wire n2433;
  wire n2435;
  wire n2437;
  wire n2439;
  wire n2440;
  wire n2443;
  wire n2446;
  wire n2448;
  wire n2450;
  wire n2452;
  wire n2453;
  wire n2455;
  wire n2458;
  wire [1:0] n2459;
  reg n2462;
  reg n2465;
  reg n2468;
  reg [3:0] n2471;
  reg n2474;
  reg [3:0] n2477;
  wire n2478;
  reg n2479;
  reg n2482;
  wire n2484;
  wire n2485;
  wire n2491;
  wire n2494;
  wire n2496;
  wire n2498;
  wire n2500;
  wire n2502;
  wire [3:0] n2504;
  wire n2506;
  wire [3:0] n2508;
  wire n2509;
  wire n2510;
  wire n2512;
  wire n2514;
  wire n2516;
  wire n2518;
  wire n2519;
  wire n2520;
  wire n2523;
  wire n2526;
  wire n2528;
  wire n2530;
  wire n2532;
  wire n2534;
  wire n2537;
  wire n2539;
  wire n2541;
  wire n2542;
  wire n2543;
  wire n2544;
  wire n2547;
  wire n2550;
  wire n2553;
  wire n2555;
  wire n2557;
  wire n2559;
  wire n2561;
  wire n2564;
  wire n2567;
  wire n2569;
  wire n2571;
  wire n2572;
  wire n2575;
  wire n2578;
  wire n2580;
  wire n2582;
  wire n2583;
  wire n2586;
  wire n2589;
  wire n2591;
  wire n2592;
  wire n2593;
  wire n2595;
  wire n2602;
  wire n2605;
  wire [1:0] n2608;
  wire n2610;
  wire [1:0] n2611;
  wire n2613;
  wire n2616;
  wire n2619;
  wire n2621;
  wire [1:0] n2622;
  wire n2624;
  wire n2627;
  wire n2630;
  wire n2632;
  wire [2:0] n2633;
  reg n2635;
  reg n2637;
  reg n2640;
  reg n2641;
  reg n2643;
  reg [3:0] n2646;
  reg [1:0] n2648;
  reg n2650;
  wire n2652;
  wire n2653;
  wire n2655;
  wire n2658;
  wire n2661;
  wire n2663;
  wire n2664;
  wire n2670;
  wire n2673;
  wire n2675;
  wire n2677;
  wire n2679;
  wire n2681;
  wire n2683;
  wire n2684;
  wire n2686;
  wire n2687;
  wire n2690;
  wire n2691;
  wire n2692;
  wire n2694;
  wire n2695;
  wire n2701;
  wire n2704;
  wire n2706;
  wire n2708;
  wire n2710;
  wire n2712;
  wire n2714;
  wire n2715;
  wire n2717;
  wire n2718;
  wire [3:0] n2721;
  wire n2724;
  wire [3:0] n2726;
  wire n2728;
  wire n2729;
  wire n2735;
  wire n2738;
  wire n2740;
  wire n2742;
  wire [3:0] n2744;
  wire n2746;
  wire n2748;
  wire n2750;
  wire [4:0] n2752;
  wire [2:0] n2753;
  wire [7:0] n2754;
  wire n2756;
  wire [1:0] n2757;
  reg n2760;
  reg n2763;
  reg n2766;
  reg [7:0] n2767;
  reg n2769;
  wire n2771;
  wire n2773;
  wire n2775;
  wire [7:0] n2776;
  wire n2777;
  wire n2779;
  wire n2780;
  wire n2782;
  wire n2785;
  wire [1:0] n2788;
  wire n2790;
  wire n2793;
  wire n2796;
  wire n2798;
  wire n2800;
  wire [1:0] n2802;
  wire n2804;
  wire n2806;
  wire n2807;
  wire n2809;
  wire n2812;
  wire n2814;
  wire n2815;
  wire n2821;
  wire n2824;
  wire n2826;
  wire n2828;
  wire n2830;
  wire n2832;
  wire n2833;
  wire n2835;
  wire n2838;
  wire n2840;
  wire n2841;
  wire n2847;
  wire n2850;
  wire n2852;
  wire n2854;
  wire n2856;
  wire n2858;
  wire n2859;
  wire n2861;
  wire n2864;
  wire n2866;
  wire n2867;
  wire n2873;
  wire n2876;
  wire n2878;
  wire n2880;
  wire n2882;
  wire n2884;
  wire n2885;
  wire n2886;
  wire [3:0] n2889;
  wire n2890;
  wire n2892;
  wire n2893;
  wire n2896;
  wire n2897;
  wire n2898;
  wire n2900;
  wire n2901;
  wire n2907;
  wire n2910;
  wire n2912;
  wire n2914;
  wire n2916;
  wire n2918;
  wire n2920;
  wire n2921;
  wire n2923;
  wire n2926;
  wire n2929;
  wire n2931;
  wire n2932;
  wire n2938;
  wire n2941;
  wire n2943;
  wire n2945;
  wire n2947;
  wire n2949;
  wire n2951;
  wire n2952;
  wire n2954;
  wire n2955;
  wire n2958;
  wire n2961;
  wire n2962;
  wire n2963;
  wire n2965;
  wire n2966;
  wire n2972;
  wire n2975;
  wire n2977;
  wire n2979;
  wire n2981;
  wire n2983;
  wire n2985;
  wire n2987;
  wire n2989;
  wire n2990;
  wire n2993;
  wire n2995;
  wire n2996;
  wire n2997;
  wire n2999;
  wire n3006;
  wire n3009;
  wire [1:0] n3012;
  wire n3014;
  wire n3019;
  wire [1:0] n3020;
  reg n3023;
  reg n3026;
  reg n3027;
  reg n3030;
  reg [1:0] n3032;
  wire n3034;
  wire n3036;
  wire n3039;
  wire n3042;
  wire n3045;
  wire n3047;
  wire n3049;
  wire n3052;
  wire n3055;
  wire n3058;
  wire n3060;
  wire n3061;
  wire n3062;
  wire n3064;
  wire n3071;
  wire n3074;
  wire [1:0] n3077;
  wire n3079;
  wire n3081;
  wire [1:0] n3082;
  reg n3085;
  reg n3086;
  reg n3088;
  reg [1:0] n3090;
  reg n3093;
  wire n3095;
  wire n3096;
  wire n3098;
  wire n3099;
  wire n3100;
  wire n3101;
  wire n3103;
  wire n3110;
  wire n3113;
  wire [1:0] n3116;
  wire n3117;
  wire n3119;
  wire [1:0] n3121;
  wire n3123;
  wire n3124;
  wire n3127;
  wire n3129;
  wire n3131;
  wire n3134;
  wire n3137;
  wire n3139;
  wire n3141;
  wire n3142;
  wire n3145;
  wire n3148;
  wire n3151;
  wire n3154;
  wire n3156;
  wire n3158;
  wire n3160;
  wire n3162;
  wire n3164;
  wire n3165;
  wire [1:0] n3167;
  wire [3:0] n3168;
  wire n3171;
  wire n3174;
  wire n3177;
  wire [2:0] n3178;
  wire [1:0] n3179;
  reg [1:0] n3180;
  wire n3182;
  wire n3184;
  wire n3186;
  wire [2:0] n3187;
  reg n3190;
  reg n3194;
  wire [1:0] n3195;
  reg [1:0] n3196;
  wire [1:0] n3197;
  reg [1:0] n3198;
  wire [3:0] n3199;
  reg [3:0] n3200;
  reg n3202;
  reg n3206;
  wire n3208;
  wire n3210;
  wire n3211;
  wire n3214;
  wire n3216;
  wire n3218;
  wire [7:0] n3219;
  wire [7:0] n3220;
  wire n3221;
  wire n3222;
  wire n3224;
  wire n3225;
  wire [1:0] n3226;
  wire [7:0] n3228;
  wire n3230;
  wire n3233;
  wire n3235;
  wire [2:0] n3236;
  reg n3240;
  wire [3:0] n3241;
  wire [3:0] n3242;
  reg [3:0] n3243;
  wire [3:0] n3244;
  wire [3:0] n3245;
  reg [3:0] n3246;
  reg n3249;
  reg n3253;
  wire n3255;
  wire n3257;
  wire [1:0] n3258;
  reg n3261;
  reg n3264;
  reg n3267;
  reg n3271;
  wire n3273;
  wire n3275;
  wire n3277;
  wire n3279;
  wire [7:0] n3280;
  wire [7:0] n3281;
  wire n3282;
  wire n3283;
  wire n3285;
  wire n3286;
  wire n3288;
  wire n3289;
  wire n3290;
  wire [1:0] n3293;
  wire n3296;
  wire [1:0] n3298;
  wire n3300;
  wire n3303;
  wire n3306;
  wire n3308;
  wire n3310;
  wire [1:0] n3312;
  wire n3314;
  wire n3316;
  wire n3317;
  wire n3318;
  wire n3321;
  wire n3324;
  wire n3325;
  wire n3327;
  wire n3328;
  wire n3331;
  wire n3334;
  wire n3336;
  wire [1:0] n3337;
  reg n3339;
  reg n3342;
  reg n3345;
  wire n3347;
  wire n3348;
  wire n3349;
  wire n3352;
  wire n3355;
  wire n3358;
  wire n3361;
  wire n3363;
  wire n3365;
  wire n3367;
  wire n3369;
  wire n3371;
  wire n3372;
  wire n3373;
  wire n3375;
  wire n3377;
  wire n3380;
  wire n3382;
  wire n3384;
  wire n3385;
  wire n3386;
  wire n3388;
  wire n3395;
  wire n3398;
  wire [1:0] n3401;
  wire n3403;
  wire n3408;
  wire n3413;
  wire [2:0] n3414;
  reg n3417;
  reg n3420;
  reg n3423;
  reg n3424;
  reg n3427;
  reg [3:0] n3430;
  reg [1:0] n3432;
  wire n3434;
  wire n3436;
  wire n3441;
  wire [1:0] n3442;
  reg n3445;
  reg n3448;
  reg n3451;
  reg [3:0] n3454;
  wire n3456;
  wire n3458;
  wire n3460;
  wire [3:0] n3462;
  wire n3464;
  wire n3465;
  wire n3467;
  wire [1:0] n3468;
  wire n3470;
  wire n3471;
  wire n3472;
  wire n3475;
  wire n3478;
  wire n3481;
  wire n3484;
  wire n3486;
  wire n3488;
  wire n3490;
  wire n3492;
  wire n3495;
  wire n3498;
  wire n3500;
  wire n3502;
  wire n3504;
  wire n3506;
  wire n3508;
  wire n3510;
  wire n3512;
  wire [1:0] n3513;
  wire n3515;
  wire n3516;
  wire n3517;
  wire n3520;
  wire n3523;
  wire n3526;
  wire n3528;
  wire n3530;
  wire n3532;
  wire [2:0] n3533;
  reg n3537;
  reg n3541;
  reg n3543;
  reg n3545;
  reg n3547;
  reg [3:0] n3550;
  wire n3552;
  wire n3554;
  wire n3556;
  wire n3558;
  wire n3560;
  wire n3562;
  wire n3564;
  wire n3566;
  wire [3:0] n3568;
  wire n3570;
  wire n3572;
  wire n3574;
  wire n3576;
  wire n3578;
  wire n3581;
  wire n3584;
  wire n3586;
  wire n3587;
  wire n3588;
  wire n3591;
  wire n3592;
  wire n3594;
  wire n3595;
  wire n3596;
  wire n3597;
  wire n3598;
  wire n3601;
  wire n3604;
  wire n3607;
  wire n3609;
  wire n3611;
  wire n3614;
  wire n3616;
  wire n3618;
  wire n3620;
  wire n3622;
  wire n3623;
  wire n3625;
  wire n3626;
  wire n3629;
  wire n3632;
  wire n3634;
  wire n3636;
  wire n3637;
  wire n3640;
  wire n3643;
  wire n3645;
  wire n3646;
  wire n3648;
  wire n3650;
  wire n3652;
  wire [2:0] n3653;
  reg n3656;
  reg n3659;
  reg n3662;
  reg n3665;
  reg [1:0] n3669;
  reg n3672;
  wire n3674;
  wire n3676;
  wire n3679;
  wire n3682;
  wire n3684;
  wire n3686;
  wire n3688;
  wire n3690;
  wire [2:0] n3691;
  reg n3694;
  reg n3697;
  reg n3699;
  reg n3702;
  reg n3704;
  wire n3705;
  wire n3706;
  wire n3708;
  wire n3710;
  wire n3712;
  wire n3714;
  wire [1:0] n3716;
  wire n3718;
  wire n3720;
  wire n3722;
  wire n3724;
  wire n3726;
  wire n3727;
  wire n3729;
  wire n3730;
  wire n3732;
  wire n3733;
  wire n3736;
  wire n3738;
  wire n3741;
  wire n3744;
  wire n3747;
  wire [3:0] n3750;
  wire n3752;
  wire n3754;
  wire n3756;
  wire n3758;
  wire n3760;
  wire n3761;
  wire n3762;
  wire n3765;
  wire n3767;
  wire n3770;
  wire n3773;
  wire n3776;
  wire [3:0] n3779;
  wire n3781;
  wire n3783;
  wire n3785;
  wire n3787;
  wire n3789;
  wire n3790;
  wire n3793;
  wire n3796;
  wire n3798;
  wire n3800;
  wire n3802;
  wire n3804;
  wire n3805;
  wire n3808;
  wire n3811;
  wire n3813;
  wire n3815;
  wire n3817;
  wire n3819;
  wire n3820;
  wire n3822;
  wire n3825;
  wire n3827;
  wire n3829;
  wire n3832;
  wire n3834;
  wire n3836;
  wire n3837;
  wire n3840;
  wire n3843;
  wire n3845;
  wire n3847;
  wire n3849;
  wire n3851;
  wire n3854;
  wire n3857;
  wire n3859;
  wire n3860;
  wire n3861;
  wire n3863;
  wire n3870;
  wire n3873;
  wire [1:0] n3876;
  wire n3878;
  wire n3879;
  wire n3882;
  wire n3884;
  wire n3885;
  wire [3:0] n3888;
  wire n3890;
  wire [2:0] n3891;
  reg n3894;
  reg n3897;
  reg n3900;
  reg n3901;
  reg n3904;
  reg [3:0] n3906;
  reg n3908;
  reg [1:0] n3910;
  reg n3913;
  wire n3915;
  wire n3916;
  wire n3917;
  wire n3919;
  wire n3926;
  wire n3929;
  wire [1:0] n3932;
  wire n3934;
  wire n3939;
  wire n3944;
  wire [2:0] n3945;
  reg n3948;
  reg n3951;
  reg n3954;
  reg n3955;
  reg n3958;
  reg [3:0] n3961;
  reg [1:0] n3963;
  wire n3965;
  wire n3967;
  wire n3972;
  wire [1:0] n3973;
  reg n3976;
  reg n3979;
  reg n3982;
  reg [3:0] n3985;
  wire n3987;
  wire n3989;
  wire n3991;
  wire [3:0] n3993;
  wire n3995;
  wire [66:0] n3996;
  reg n3998;
  reg n4001;
  reg n4004;
  reg n4007;
  reg n4010;
  reg n4013;
  reg n4016;
  reg n4019;
  reg n4022;
  reg n4024;
  reg n4026;
  reg n4029;
  reg n4032;
  reg n4035;
  reg n4038;
  reg n4041;
  reg n4044;
  reg n4047;
  reg n4050;
  reg n4053;
  reg n4056;
  reg n4059;
  reg n4062;
  reg n4065;
  reg n4068;
  reg n4071;
  reg n4074;
  reg [3:0] n4078;
  reg n4081;
  reg n4084;
  reg n4087;
  reg n4090;
  reg n4093;
  reg n4097;
  reg n4102;
  reg n4106;
  reg n4109;
  reg n4112;
  reg [3:0] n4122;
  wire n4124;
  reg n4125;
  wire [1:0] n4126;
  reg [1:0] n4128;
  reg n4131;
  reg n4134;
  reg [1:0] n4137;
  reg n4140;
  reg n4143;
  reg n4146;
  reg n4149;
  reg n4152;
  reg n4155;
  reg n4158;
  reg n4161;
  reg n4164;
  reg n4167;
  reg n4170;
  reg n4173;
  reg n4176;
  reg n4179;
  reg n4182;
  reg n4207;
  reg n4210;
  reg n4213;
  reg n4216;
  reg n4219;
  reg n4222;
  reg n4225;
  reg n4228;
  reg n4231;
  reg [7:0] n4233;
  reg n4234;
  reg n4236;
  reg n4239;
  reg n4242;
  reg n4245;
  reg n4248;
  reg n4251;
  reg n4254;
  reg n4257;
  reg n4260;
  reg n4263;
  reg n4266;
  wire n4270;
  wire n4273;
  wire n4275;
  wire n4277;
  wire n4279;
  wire n4281;
  wire n4282;
  wire n4283;
  wire n4285;
  wire n4287;
  wire n4289;
  wire n4293;
  wire n4295;
  wire [7:0] n4309;
  wire n4311;
  wire n4312;
  wire n4313;
  wire n4314;
  wire [2:0] n4315;
  wire [7:0] n4316;
  reg [7:0] n4317;
  wire n4318;
  reg n4319;
  reg n4320;
  wire n4321;
  reg n4322;
  wire n4323;
  reg n4324;
  wire [6:0] n4325;
  reg [6:0] n4326;
  assign t0_dir_o = t0_dir_q; //(module output)
  assign data_o = n4309; //(module output)
  assign alu_write_accu_o = n3998; //(module output)
  assign alu_write_shadow_o = n4001; //(module output)
  assign alu_write_temp_reg_o = n4004; //(module output)
  assign alu_read_alu_o = n4007; //(module output)
  assign bus_write_bus_o = n4010; //(module output)
  assign bus_read_bus_o = n4314; //(module output)
  assign bus_ibf_int_o = n4013; //(module output)
  assign bus_en_dma_o = n4016; //(module output)
  assign bus_en_flags_o = n4019; //(module output)
  assign bus_write_sts_o = n4022; //(module output)
  assign dm_write_dmem_addr_o = n4024; //(module output)
  assign dm_write_dmem_o = n4311; //(module output)
  assign dm_read_dmem_o = n4026; //(module output)
  assign p0_write_p0_o = n4029; //(module output)
  assign p0_read_p0_o = n4032; //(module output)
  assign p1_write_p1_o = n4035; //(module output)
  assign p1_read_p1_o = n4038; //(module output)
  assign p2_write_p2_o = n4041; //(module output)
  assign p2_write_exp_o = n4044; //(module output)
  assign p2_read_p2_o = n4047; //(module output)
  assign p2_read_exp_o = n4050; //(module output)
  assign pm_write_pcl_o = n4053; //(module output)
  assign pm_read_pcl_o = n4056; //(module output)
  assign pm_write_pch_o = n4059; //(module output)
  assign pm_read_pch_o = n4062; //(module output)
  assign pm_read_pmem_o = n1777; //(module output)
  assign psw_read_psw_o = n4065; //(module output)
  assign psw_read_sp_o = n4068; //(module output)
  assign psw_write_psw_o = n4071; //(module output)
  assign psw_write_sp_o = n4074; //(module output)
  assign alu_op_o = n4078; //(module output)
  assign alu_use_carry_o = n4081; //(module output)
  assign alu_da_high_o = n4084; //(module output)
  assign alu_accu_low_o = n4087; //(module output)
  assign alu_p06_temp_reg_o = n4090; //(module output)
  assign alu_p60_temp_reg_o = n4093; //(module output)
  assign bus_output_pcl_o = n1780; //(module output)
  assign bus_bidir_bus_o = n4097; //(module output)
  assign clk_multi_cycle_o = opc_multi_cycle_s; //(module output)
  assign clk_assert_psen_o = n1783; //(module output)
  assign clk_assert_prog_o = n4102; //(module output)
  assign clk_assert_rd_o = n4106; //(module output)
  assign clk_assert_wr_o = n4109; //(module output)
  assign cnd_compute_take_o = n4112; //(module output)
  assign cnd_branch_cond_o = n4122; //(module output)
  assign cnd_comp_value_o = n4315; //(module output)
  assign cnd_f1_o = f1_q; //(module output)
  assign cnd_tf_o = tf_s; //(module output)
  assign dm_addr_type_o = n4128; //(module output)
  assign p1_read_reg_o = n4131; //(module output)
  assign p2_read_reg_o = n4134; //(module output)
  assign p2_output_pch_o = n1786; //(module output)
  assign pm_inc_pc_o = n4312; //(module output)
  assign pm_write_pmem_addr_o = n4313; //(module output)
  assign pm_addr_type_o = n4137; //(module output)
  assign psw_special_data_o = n4140; //(module output)
  assign psw_inc_stackp_o = n4143; //(module output)
  assign psw_dec_stackp_o = n4146; //(module output)
  assign psw_write_carry_o = n4149; //(module output)
  assign psw_write_aux_carry_o = n4152; //(module output)
  assign psw_write_f0_o = n4155; //(module output)
  assign psw_write_bs_o = n4158; //(module output)
  assign tim_read_timer_o = n4161; //(module output)
  assign tim_write_timer_o = n4164; //(module output)
  assign tim_start_t_o = n4167; //(module output)
  assign tim_start_cnt_o = n4170; //(module output)
  assign tim_stop_tcnt_o = n4173; //(module output)
  assign adc_sel_an0_o = n4176; //(module output)
  assign adc_sel_an1_o = n4179; //(module output)
  assign adc_read_adc_o = n4182; //(module output)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:188:10 */
  assign opc_multi_cycle_s = n1683; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:189:10 */
  assign opc_read_bus_s = n1789; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:190:10 */
  assign opc_inj_int_s = n1792; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:191:10 */
  assign opc_opcode_q = n4317; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:192:10 */
  assign opc_mnemonic_s = n1685; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:193:10 */
  assign last_cycle_s = n1693; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:196:10 */
  assign assert_psen_s = n4207; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:199:10 */
  assign branch_taken_s = n4210; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:200:10 */
  assign branch_taken_q = n4319; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:201:10 */
  assign pm_inc_pc_s = n1795; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:202:10 */
  assign pm_write_pmem_addr_s = n1798; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:204:10 */
  assign add_inc_pc_s = n4213; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:206:10 */
  assign add_write_pmem_addr_s = n4216; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:209:10 */
  assign clear_f1_s = n4219; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:210:10 */
  assign cpl_f1_s = n4222; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:211:10 */
  assign f1_q = n4320; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:213:10 */
  assign clear_mb_s = n4225; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:214:10 */
  assign set_mb_s = n4228; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:215:10 */
  assign mb_q = n4322; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:218:10 */
  assign ent0_clk_s = n4231; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:219:10 */
  assign t0_dir_q = n4324; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:221:10 */
  assign data_s = n4233; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:222:10 */
  assign read_dec_s = n4234; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:226:10 */
  assign bus_read_bus_s = n1801; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:227:10 */
  assign add_read_bus_s = n4236; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:229:10 */
  assign dm_write_dmem_s = n4239; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:231:10 */
  assign p2_output_exp_s = n4242; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:233:10 */
  assign movx_first_cycle_s = n4245; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:236:10 */
  assign jtf_executed_s = n4248; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:237:10 */
  assign en_tcnti_s = n4251; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:238:10 */
  assign dis_tcnti_s = n4254; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:239:10 */
  assign en_i_s = n4257; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:240:10 */
  assign dis_i_s = n4260; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:242:10 */
  assign retr_executed_s = n4263; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:243:10 */
  assign int_executed_s = n4266; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:248:10 */
  assign mnemonic_rec_s = n1663; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:249:10 */
  assign mnemonic_q = n4326; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:480:7 */
  assign n894 = opc_opcode_q == 8'b10011000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:485:7 */
  assign n896 = opc_opcode_q == 8'b01110101;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:489:7 */
  assign n898 = opc_opcode_q == 8'b00001000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:494:7 */
  assign n900 = opc_opcode_q == 8'b10000110;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:499:7 */
  assign n902 = opc_opcode_q == 8'b10000000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:499:23 */
  assign n904 = opc_opcode_q == 8'b10000001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:499:23 */
  assign n905 = n902 | n904;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:499:36 */
  assign n907 = opc_opcode_q == 8'b10010000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:499:36 */
  assign n908 = n905 | n907;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:500:23 */
  assign n910 = opc_opcode_q == 8'b10010001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:500:23 */
  assign n911 = n908 | n910;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:505:7 */
  assign n913 = opc_opcode_q == 8'b10001000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:510:7 */
  assign n915 = opc_opcode_q == 8'b00000010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:515:7 */
  assign n917 = opc_opcode_q == 8'b11100101;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:515:23 */
  assign n919 = opc_opcode_q == 8'b11110101;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:515:23 */
  assign n920 = n917 | n919;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:478:5 */
  assign n921 = {n920, n915, n913, n911, n900, n898, n896, n894};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:478:5 */
  always @*
    case (n921)
      8'b10000000: n931 = 7'b0110011;
      8'b01000000: n931 = 7'b0101110;
      8'b00100000: n931 = 7'b0101100;
      8'b00010000: n931 = 7'b0101000;
      8'b00001000: n931 = 7'b0011011;
      8'b00000100: n931 = 7'b0010101;
      8'b00000010: n931 = 7'b0010010;
      8'b00000001: n931 = 7'b0000101;
      default: n931 = 7'b0000000;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:478:5 */
  always @*
    case (n921)
      8'b10000000: n940 = 1'b0;
      8'b01000000: n940 = 1'b1;
      8'b00100000: n940 = 1'b1;
      8'b00010000: n940 = 1'b1;
      8'b00001000: n940 = 1'b1;
      8'b00000100: n940 = 1'b1;
      8'b00000010: n940 = 1'b0;
      8'b00000001: n940 = 1'b1;
      default: n940 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:524:19 */
  assign n943 = n931 == 7'b0000000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:373:7 */
  assign n953 = opc_opcode_q == 8'b10011001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:373:23 */
  assign n955 = opc_opcode_q == 8'b10011010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:373:23 */
  assign n956 = n953 | n955;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:378:7 */
  assign n958 = opc_opcode_q == 8'b10000101;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:378:23 */
  assign n960 = opc_opcode_q == 8'b10100101;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:378:23 */
  assign n961 = n958 | n960;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:383:7 */
  assign n963 = opc_opcode_q == 8'b10010101;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:383:23 */
  assign n965 = opc_opcode_q == 8'b10110101;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:383:23 */
  assign n966 = n963 | n965;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:388:7 */
  assign n968 = opc_opcode_q == 8'b11001000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:388:23 */
  assign n970 = opc_opcode_q == 8'b11001001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:388:23 */
  assign n971 = n968 | n970;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:388:36 */
  assign n973 = opc_opcode_q == 8'b11001010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:388:36 */
  assign n974 = n971 | n973;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:388:49 */
  assign n976 = opc_opcode_q == 8'b11001011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:388:49 */
  assign n977 = n974 | n976;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:388:62 */
  assign n979 = opc_opcode_q == 8'b11001100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:388:62 */
  assign n980 = n977 | n979;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:389:23 */
  assign n982 = opc_opcode_q == 8'b11001101;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:389:23 */
  assign n983 = n980 | n982;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:389:36 */
  assign n985 = opc_opcode_q == 8'b11001110;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:389:36 */
  assign n986 = n983 | n985;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:389:49 */
  assign n988 = opc_opcode_q == 8'b11001111;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:389:49 */
  assign n989 = n986 | n988;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:393:7 */
  assign n991 = opc_opcode_q == 8'b00010101;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:393:23 */
  assign n993 = opc_opcode_q == 8'b00000101;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:393:23 */
  assign n994 = n991 | n993;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:398:7 */
  assign n996 = opc_opcode_q == 8'b00110101;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:398:23 */
  assign n998 = opc_opcode_q == 8'b00100101;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:398:23 */
  assign n999 = n996 | n998;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:403:7 */
  assign n1001 = opc_opcode_q == 8'b00010010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:403:23 */
  assign n1003 = opc_opcode_q == 8'b00110010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:403:23 */
  assign n1004 = n1001 | n1003;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:403:36 */
  assign n1006 = opc_opcode_q == 8'b01010010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:403:36 */
  assign n1007 = n1004 | n1006;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:403:49 */
  assign n1009 = opc_opcode_q == 8'b01110010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:403:49 */
  assign n1010 = n1007 | n1009;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:403:62 */
  assign n1012 = opc_opcode_q == 8'b10010010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:403:62 */
  assign n1013 = n1010 | n1012;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:404:23 */
  assign n1015 = opc_opcode_q == 8'b10110010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:404:23 */
  assign n1016 = n1013 | n1015;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:404:36 */
  assign n1018 = opc_opcode_q == 8'b11010010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:404:36 */
  assign n1019 = n1016 | n1018;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:404:49 */
  assign n1021 = opc_opcode_q == 8'b11110010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:404:49 */
  assign n1022 = n1019 | n1021;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:409:7 */
  assign n1024 = opc_opcode_q == 8'b10110110;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:409:23 */
  assign n1026 = opc_opcode_q == 8'b01110110;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:409:23 */
  assign n1027 = n1024 | n1026;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:415:7 */
  assign n1029 = opc_opcode_q == 8'b00100110;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:415:23 */
  assign n1031 = opc_opcode_q == 8'b01000110;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:415:23 */
  assign n1032 = n1029 | n1031;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:416:23 */
  assign n1034 = opc_opcode_q == 8'b00110110;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:416:23 */
  assign n1035 = n1032 | n1034;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:417:23 */
  assign n1037 = opc_opcode_q == 8'b01010110;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:417:23 */
  assign n1038 = n1035 | n1037;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:423:7 */
  assign n1040 = opc_opcode_q == 8'b11000111;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:427:7 */
  assign n1042 = opc_opcode_q == 8'b11010111;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:431:7 */
  assign n1044 = opc_opcode_q == 8'b11100011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:436:7 */
  assign n1046 = opc_opcode_q == 8'b10001001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:436:23 */
  assign n1048 = opc_opcode_q == 8'b10001010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:436:23 */
  assign n1049 = n1046 | n1048;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:441:7 */
  assign n1051 = opc_opcode_q == 8'b10010011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:446:7 */
  assign n1053 = opc_opcode_q == 8'b11000101;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:446:23 */
  assign n1055 = opc_opcode_q == 8'b11010101;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:446:23 */
  assign n1056 = n1053 | n1055;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:371:5 */
  assign n1057 = {n1056, n1051, n1049, n1044, n1042, n1040, n1038, n1027, n1022, n999, n994, n989, n966, n961, n956};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:371:5 */
  always @*
    case (n1057)
      15'b100000000000000: n1074 = 7'b0110100;
      15'b010000000000000: n1074 = 7'b0110000;
      15'b001000000000000: n1074 = 7'b0101100;
      15'b000100000000000: n1074 = 7'b0100111;
      15'b000010000000000: n1074 = 7'b0100010;
      15'b000001000000000: n1074 = 7'b0100000;
      15'b000000100000000: n1074 = 7'b0011100;
      15'b000000010000000: n1074 = 7'b0011000;
      15'b000000001000000: n1074 = 7'b0010110;
      15'b000000000100000: n1074 = 7'b0010000;
      15'b000000000010000: n1074 = 7'b0001111;
      15'b000000000001000: n1074 = 7'b0001110;
      15'b000000000000100: n1074 = 7'b0001100;
      15'b000000000000010: n1074 = 7'b0001001;
      15'b000000000000001: n1074 = 7'b0000101;
      default: n1074 = 7'b0000000;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:371:5 */
  always @*
    case (n1057)
      15'b100000000000000: n1084 = 1'b0;
      15'b010000000000000: n1084 = 1'b1;
      15'b001000000000000: n1084 = 1'b1;
      15'b000100000000000: n1084 = 1'b1;
      15'b000010000000000: n1084 = 1'b0;
      15'b000001000000000: n1084 = 1'b0;
      15'b000000100000000: n1084 = 1'b1;
      15'b000000010000000: n1084 = 1'b1;
      15'b000000001000000: n1084 = 1'b1;
      15'b000000000100000: n1084 = 1'b0;
      15'b000000000010000: n1084 = 1'b0;
      15'b000000000001000: n1084 = 1'b0;
      15'b000000000000100: n1084 = 1'b0;
      15'b000000000000010: n1084 = 1'b0;
      15'b000000000000001: n1084 = 1'b1;
      default: n1084 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:455:19 */
  assign n1087 = n1074 == 7'b0000000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:135:7 */
  assign n1097 = opc_opcode_q == 8'b01101000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:135:23 */
  assign n1099 = opc_opcode_q == 8'b01101001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:135:23 */
  assign n1100 = n1097 | n1099;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:135:36 */
  assign n1102 = opc_opcode_q == 8'b01101010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:135:36 */
  assign n1103 = n1100 | n1102;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:135:49 */
  assign n1105 = opc_opcode_q == 8'b01101011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:135:49 */
  assign n1106 = n1103 | n1105;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:135:62 */
  assign n1108 = opc_opcode_q == 8'b01101100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:135:62 */
  assign n1109 = n1106 | n1108;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:136:23 */
  assign n1111 = opc_opcode_q == 8'b01101101;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:136:23 */
  assign n1112 = n1109 | n1111;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:136:36 */
  assign n1114 = opc_opcode_q == 8'b01101110;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:136:36 */
  assign n1115 = n1112 | n1114;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:136:49 */
  assign n1117 = opc_opcode_q == 8'b01101111;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:136:49 */
  assign n1118 = n1115 | n1117;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:136:62 */
  assign n1120 = opc_opcode_q == 8'b01100000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:136:62 */
  assign n1121 = n1118 | n1120;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:137:23 */
  assign n1123 = opc_opcode_q == 8'b01100001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:137:23 */
  assign n1124 = n1121 | n1123;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:137:36 */
  assign n1126 = opc_opcode_q == 8'b01111000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:137:36 */
  assign n1127 = n1124 | n1126;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:138:23 */
  assign n1129 = opc_opcode_q == 8'b01111001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:138:23 */
  assign n1130 = n1127 | n1129;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:138:36 */
  assign n1132 = opc_opcode_q == 8'b01111010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:138:36 */
  assign n1133 = n1130 | n1132;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:138:49 */
  assign n1135 = opc_opcode_q == 8'b01111011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:138:49 */
  assign n1136 = n1133 | n1135;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:138:62 */
  assign n1138 = opc_opcode_q == 8'b01111100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:138:62 */
  assign n1139 = n1136 | n1138;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:139:23 */
  assign n1141 = opc_opcode_q == 8'b01111101;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:139:23 */
  assign n1142 = n1139 | n1141;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:139:36 */
  assign n1144 = opc_opcode_q == 8'b01111110;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:139:36 */
  assign n1145 = n1142 | n1144;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:139:49 */
  assign n1147 = opc_opcode_q == 8'b01111111;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:139:49 */
  assign n1148 = n1145 | n1147;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:139:62 */
  assign n1150 = opc_opcode_q == 8'b01110000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:139:62 */
  assign n1151 = n1148 | n1150;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:140:23 */
  assign n1153 = opc_opcode_q == 8'b01110001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:140:23 */
  assign n1154 = n1151 | n1153;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:144:7 */
  assign n1156 = opc_opcode_q == 8'b00000011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:144:23 */
  assign n1158 = opc_opcode_q == 8'b00010011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:144:23 */
  assign n1159 = n1156 | n1158;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:150:7 */
  assign n1161 = opc_opcode_q == 8'b01011000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:150:23 */
  assign n1163 = opc_opcode_q == 8'b01011001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:150:23 */
  assign n1164 = n1161 | n1163;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:150:36 */
  assign n1166 = opc_opcode_q == 8'b01011010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:150:36 */
  assign n1167 = n1164 | n1166;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:150:49 */
  assign n1169 = opc_opcode_q == 8'b01011011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:150:49 */
  assign n1170 = n1167 | n1169;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:150:62 */
  assign n1172 = opc_opcode_q == 8'b01011100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:150:62 */
  assign n1173 = n1170 | n1172;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:151:23 */
  assign n1175 = opc_opcode_q == 8'b01011101;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:151:23 */
  assign n1176 = n1173 | n1175;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:151:36 */
  assign n1178 = opc_opcode_q == 8'b01011110;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:151:36 */
  assign n1179 = n1176 | n1178;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:151:49 */
  assign n1181 = opc_opcode_q == 8'b01011111;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:151:49 */
  assign n1182 = n1179 | n1181;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:151:62 */
  assign n1184 = opc_opcode_q == 8'b01010000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:151:62 */
  assign n1185 = n1182 | n1184;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:152:23 */
  assign n1187 = opc_opcode_q == 8'b01010001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:152:23 */
  assign n1188 = n1185 | n1187;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:156:7 */
  assign n1190 = opc_opcode_q == 8'b01010011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:161:7 */
  assign n1192 = opc_opcode_q == 8'b00010100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:161:23 */
  assign n1194 = opc_opcode_q == 8'b00110100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:161:23 */
  assign n1195 = n1192 | n1194;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:161:36 */
  assign n1197 = opc_opcode_q == 8'b01010100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:161:36 */
  assign n1198 = n1195 | n1197;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:161:49 */
  assign n1200 = opc_opcode_q == 8'b01110100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:161:49 */
  assign n1201 = n1198 | n1200;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:161:62 */
  assign n1203 = opc_opcode_q == 8'b10010100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:161:62 */
  assign n1204 = n1201 | n1203;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:162:23 */
  assign n1206 = opc_opcode_q == 8'b10110100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:162:23 */
  assign n1207 = n1204 | n1206;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:162:36 */
  assign n1209 = opc_opcode_q == 8'b11010100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:162:36 */
  assign n1210 = n1207 | n1209;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:162:49 */
  assign n1212 = opc_opcode_q == 8'b11110100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:162:49 */
  assign n1213 = n1210 | n1212;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:167:7 */
  assign n1215 = opc_opcode_q == 8'b00100111;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:171:7 */
  assign n1217 = opc_opcode_q == 8'b10010111;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:175:7 */
  assign n1219 = opc_opcode_q == 8'b00110111;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:179:7 */
  assign n1221 = opc_opcode_q == 8'b10100111;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:183:7 */
  assign n1223 = opc_opcode_q == 8'b01010111;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:187:7 */
  assign n1225 = opc_opcode_q == 8'b00000111;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:191:7 */
  assign n1227 = opc_opcode_q == 8'b11101000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:191:23 */
  assign n1229 = opc_opcode_q == 8'b11101001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:191:23 */
  assign n1230 = n1227 | n1229;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:191:36 */
  assign n1232 = opc_opcode_q == 8'b11101010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:191:36 */
  assign n1233 = n1230 | n1232;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:191:49 */
  assign n1235 = opc_opcode_q == 8'b11101011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:191:49 */
  assign n1236 = n1233 | n1235;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:191:62 */
  assign n1238 = opc_opcode_q == 8'b11101100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:191:62 */
  assign n1239 = n1236 | n1238;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:192:23 */
  assign n1241 = opc_opcode_q == 8'b11101101;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:192:23 */
  assign n1242 = n1239 | n1241;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:192:36 */
  assign n1244 = opc_opcode_q == 8'b11101110;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:192:36 */
  assign n1245 = n1242 | n1244;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:192:49 */
  assign n1247 = opc_opcode_q == 8'b11101111;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:192:49 */
  assign n1248 = n1245 | n1247;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:197:7 */
  assign n1250 = opc_opcode_q == 8'b00001001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:197:23 */
  assign n1252 = opc_opcode_q == 8'b00001010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:197:23 */
  assign n1253 = n1250 | n1252;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:202:7 */
  assign n1255 = opc_opcode_q == 8'b00010111;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:202:23 */
  assign n1257 = opc_opcode_q == 8'b00011000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:202:23 */
  assign n1258 = n1255 | n1257;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:203:23 */
  assign n1260 = opc_opcode_q == 8'b00011001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:203:23 */
  assign n1261 = n1258 | n1260;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:203:36 */
  assign n1263 = opc_opcode_q == 8'b00011010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:203:36 */
  assign n1264 = n1261 | n1263;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:203:49 */
  assign n1266 = opc_opcode_q == 8'b00011011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:203:49 */
  assign n1267 = n1264 | n1266;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:203:62 */
  assign n1269 = opc_opcode_q == 8'b00011100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:203:62 */
  assign n1270 = n1267 | n1269;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:204:23 */
  assign n1272 = opc_opcode_q == 8'b00011101;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:204:23 */
  assign n1273 = n1270 | n1272;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:204:36 */
  assign n1275 = opc_opcode_q == 8'b00011110;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:204:36 */
  assign n1276 = n1273 | n1275;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:204:49 */
  assign n1278 = opc_opcode_q == 8'b00011111;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:204:49 */
  assign n1279 = n1276 | n1278;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:204:62 */
  assign n1281 = opc_opcode_q == 8'b00010000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:204:62 */
  assign n1282 = n1279 | n1281;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:205:23 */
  assign n1284 = opc_opcode_q == 8'b00010001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:205:23 */
  assign n1285 = n1282 | n1284;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:209:7 */
  assign n1287 = opc_opcode_q == 8'b11110110;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:209:23 */
  assign n1289 = opc_opcode_q == 8'b11100110;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:209:23 */
  assign n1290 = n1287 | n1289;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:215:7 */
  assign n1292 = opc_opcode_q == 8'b00000100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:215:23 */
  assign n1294 = opc_opcode_q == 8'b00100100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:215:23 */
  assign n1295 = n1292 | n1294;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:215:36 */
  assign n1297 = opc_opcode_q == 8'b01000100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:215:36 */
  assign n1298 = n1295 | n1297;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:215:49 */
  assign n1300 = opc_opcode_q == 8'b01100100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:215:49 */
  assign n1301 = n1298 | n1300;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:215:62 */
  assign n1303 = opc_opcode_q == 8'b10000100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:215:62 */
  assign n1304 = n1301 | n1303;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:216:23 */
  assign n1306 = opc_opcode_q == 8'b10100100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:216:23 */
  assign n1307 = n1304 | n1306;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:216:36 */
  assign n1309 = opc_opcode_q == 8'b11000100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:216:36 */
  assign n1310 = n1307 | n1309;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:216:49 */
  assign n1312 = opc_opcode_q == 8'b11100100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:216:49 */
  assign n1313 = n1310 | n1312;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:221:7 */
  assign n1315 = opc_opcode_q == 8'b10110011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:226:7 */
  assign n1317 = opc_opcode_q == 8'b00010110;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:231:7 */
  assign n1319 = opc_opcode_q == 8'b10010110;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:231:23 */
  assign n1321 = opc_opcode_q == 8'b11000110;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:231:23 */
  assign n1322 = n1319 | n1321;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:237:7 */
  assign n1324 = opc_opcode_q == 8'b00100011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:242:7 */
  assign n1326 = opc_opcode_q == 8'b11111000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:242:23 */
  assign n1328 = opc_opcode_q == 8'b11111001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:242:23 */
  assign n1329 = n1326 | n1328;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:242:36 */
  assign n1331 = opc_opcode_q == 8'b11111010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:242:36 */
  assign n1332 = n1329 | n1331;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:242:49 */
  assign n1334 = opc_opcode_q == 8'b11111011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:242:49 */
  assign n1335 = n1332 | n1334;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:242:62 */
  assign n1337 = opc_opcode_q == 8'b11111100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:242:62 */
  assign n1338 = n1335 | n1337;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:243:23 */
  assign n1340 = opc_opcode_q == 8'b11111101;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:243:23 */
  assign n1341 = n1338 | n1340;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:243:36 */
  assign n1343 = opc_opcode_q == 8'b11111110;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:243:36 */
  assign n1344 = n1341 | n1343;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:243:49 */
  assign n1346 = opc_opcode_q == 8'b11111111;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:243:49 */
  assign n1347 = n1344 | n1346;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:243:62 */
  assign n1349 = opc_opcode_q == 8'b11110000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:243:62 */
  assign n1350 = n1347 | n1349;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:244:23 */
  assign n1352 = opc_opcode_q == 8'b11110001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:244:23 */
  assign n1353 = n1350 | n1352;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:248:7 */
  assign n1355 = opc_opcode_q == 8'b10101000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:248:23 */
  assign n1357 = opc_opcode_q == 8'b10101001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:248:23 */
  assign n1358 = n1355 | n1357;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:248:36 */
  assign n1360 = opc_opcode_q == 8'b10101010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:248:36 */
  assign n1361 = n1358 | n1360;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:248:49 */
  assign n1363 = opc_opcode_q == 8'b10101011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:248:49 */
  assign n1364 = n1361 | n1363;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:248:62 */
  assign n1366 = opc_opcode_q == 8'b10101100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:248:62 */
  assign n1367 = n1364 | n1366;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:249:23 */
  assign n1369 = opc_opcode_q == 8'b10101101;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:249:23 */
  assign n1370 = n1367 | n1369;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:249:36 */
  assign n1372 = opc_opcode_q == 8'b10101110;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:249:36 */
  assign n1373 = n1370 | n1372;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:249:49 */
  assign n1375 = opc_opcode_q == 8'b10101111;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:249:49 */
  assign n1376 = n1373 | n1375;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:249:62 */
  assign n1378 = opc_opcode_q == 8'b10100000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:249:62 */
  assign n1379 = n1376 | n1378;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:250:23 */
  assign n1381 = opc_opcode_q == 8'b10100001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:250:23 */
  assign n1382 = n1379 | n1381;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:254:7 */
  assign n1384 = opc_opcode_q == 8'b10111000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:254:23 */
  assign n1386 = opc_opcode_q == 8'b10111001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:254:23 */
  assign n1387 = n1384 | n1386;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:254:36 */
  assign n1389 = opc_opcode_q == 8'b10111010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:254:36 */
  assign n1390 = n1387 | n1389;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:254:49 */
  assign n1392 = opc_opcode_q == 8'b10111011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:254:49 */
  assign n1393 = n1390 | n1392;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:254:62 */
  assign n1395 = opc_opcode_q == 8'b10111100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:254:62 */
  assign n1396 = n1393 | n1395;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:255:23 */
  assign n1398 = opc_opcode_q == 8'b10111101;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:255:23 */
  assign n1399 = n1396 | n1398;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:255:36 */
  assign n1401 = opc_opcode_q == 8'b10111110;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:255:36 */
  assign n1402 = n1399 | n1401;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:255:49 */
  assign n1404 = opc_opcode_q == 8'b10111111;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:255:49 */
  assign n1405 = n1402 | n1404;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:255:62 */
  assign n1407 = opc_opcode_q == 8'b10110000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:255:62 */
  assign n1408 = n1405 | n1407;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:256:23 */
  assign n1410 = opc_opcode_q == 8'b10110001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:256:23 */
  assign n1411 = n1408 | n1410;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:261:7 */
  assign n1413 = opc_opcode_q == 8'b01100010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:261:23 */
  assign n1415 = opc_opcode_q == 8'b01000010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:261:23 */
  assign n1416 = n1413 | n1415;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:266:7 */
  assign n1418 = opc_opcode_q == 8'b00001100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:266:23 */
  assign n1420 = opc_opcode_q == 8'b00001101;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:266:23 */
  assign n1421 = n1418 | n1420;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:266:36 */
  assign n1423 = opc_opcode_q == 8'b00001110;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:266:36 */
  assign n1424 = n1421 | n1423;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:266:49 */
  assign n1426 = opc_opcode_q == 8'b00001111;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:266:49 */
  assign n1427 = n1424 | n1426;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:271:7 */
  assign n1429 = opc_opcode_q == 8'b10100011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:276:7 */
  assign n1431 = opc_opcode_q == 8'b00000000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:280:7 */
  assign n1433 = opc_opcode_q == 8'b01001000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:280:23 */
  assign n1435 = opc_opcode_q == 8'b01001001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:280:23 */
  assign n1436 = n1433 | n1435;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:280:36 */
  assign n1438 = opc_opcode_q == 8'b01001010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:280:36 */
  assign n1439 = n1436 | n1438;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:280:49 */
  assign n1441 = opc_opcode_q == 8'b01001011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:280:49 */
  assign n1442 = n1439 | n1441;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:280:62 */
  assign n1444 = opc_opcode_q == 8'b01001100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:280:62 */
  assign n1445 = n1442 | n1444;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:281:23 */
  assign n1447 = opc_opcode_q == 8'b01001101;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:281:23 */
  assign n1448 = n1445 | n1447;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:281:36 */
  assign n1450 = opc_opcode_q == 8'b01001110;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:281:36 */
  assign n1451 = n1448 | n1450;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:281:49 */
  assign n1453 = opc_opcode_q == 8'b01001111;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:281:49 */
  assign n1454 = n1451 | n1453;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:281:62 */
  assign n1456 = opc_opcode_q == 8'b01000000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:281:62 */
  assign n1457 = n1454 | n1456;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:282:23 */
  assign n1459 = opc_opcode_q == 8'b01000001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:282:23 */
  assign n1460 = n1457 | n1459;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:286:7 */
  assign n1462 = opc_opcode_q == 8'b01000011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:291:7 */
  assign n1464 = opc_opcode_q == 8'b00111100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:291:23 */
  assign n1466 = opc_opcode_q == 8'b00111101;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:291:23 */
  assign n1467 = n1464 | n1466;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:291:36 */
  assign n1469 = opc_opcode_q == 8'b00111110;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:291:36 */
  assign n1470 = n1467 | n1469;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:291:49 */
  assign n1472 = opc_opcode_q == 8'b00111111;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:291:49 */
  assign n1473 = n1470 | n1472;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:291:62 */
  assign n1475 = opc_opcode_q == 8'b10011100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:291:62 */
  assign n1476 = n1473 | n1475;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:292:23 */
  assign n1478 = opc_opcode_q == 8'b10011101;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:292:23 */
  assign n1479 = n1476 | n1478;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:292:36 */
  assign n1481 = opc_opcode_q == 8'b10011110;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:292:36 */
  assign n1482 = n1479 | n1481;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:292:49 */
  assign n1484 = opc_opcode_q == 8'b10011111;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:292:49 */
  assign n1485 = n1482 | n1484;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:292:62 */
  assign n1487 = opc_opcode_q == 8'b10001100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:292:62 */
  assign n1488 = n1485 | n1487;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:293:23 */
  assign n1490 = opc_opcode_q == 8'b10001101;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:293:23 */
  assign n1491 = n1488 | n1490;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:293:36 */
  assign n1493 = opc_opcode_q == 8'b10001110;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:293:36 */
  assign n1494 = n1491 | n1493;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:293:49 */
  assign n1496 = opc_opcode_q == 8'b10001111;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:293:49 */
  assign n1497 = n1494 | n1496;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:298:7 */
  assign n1499 = opc_opcode_q == 8'b00111001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:298:23 */
  assign n1501 = opc_opcode_q == 8'b00111010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:298:23 */
  assign n1502 = n1499 | n1501;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:303:7 */
  assign n1504 = opc_opcode_q == 8'b10000011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:308:7 */
  assign n1506 = opc_opcode_q == 8'b11100111;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:308:23 */
  assign n1508 = opc_opcode_q == 8'b11110111;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:308:23 */
  assign n1509 = n1506 | n1508;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:313:7 */
  assign n1511 = opc_opcode_q == 8'b01110111;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:313:23 */
  assign n1513 = opc_opcode_q == 8'b01100111;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:313:23 */
  assign n1514 = n1511 | n1513;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:318:7 */
  assign n1516 = opc_opcode_q == 8'b01100101;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:322:7 */
  assign n1518 = opc_opcode_q == 8'b01000101;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:322:23 */
  assign n1520 = opc_opcode_q == 8'b01010101;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:322:23 */
  assign n1521 = n1518 | n1520;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:327:7 */
  assign n1523 = opc_opcode_q == 8'b01000111;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:331:7 */
  assign n1525 = opc_opcode_q == 8'b00101000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:331:23 */
  assign n1527 = opc_opcode_q == 8'b00101001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:331:23 */
  assign n1528 = n1525 | n1527;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:331:36 */
  assign n1530 = opc_opcode_q == 8'b00101010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:331:36 */
  assign n1531 = n1528 | n1530;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:331:49 */
  assign n1533 = opc_opcode_q == 8'b00101011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:331:49 */
  assign n1534 = n1531 | n1533;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:331:62 */
  assign n1536 = opc_opcode_q == 8'b00101100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:331:62 */
  assign n1537 = n1534 | n1536;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:332:23 */
  assign n1539 = opc_opcode_q == 8'b00101101;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:332:23 */
  assign n1540 = n1537 | n1539;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:332:36 */
  assign n1542 = opc_opcode_q == 8'b00101110;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:332:36 */
  assign n1543 = n1540 | n1542;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:332:49 */
  assign n1545 = opc_opcode_q == 8'b00101111;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:332:49 */
  assign n1546 = n1543 | n1545;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:332:62 */
  assign n1548 = opc_opcode_q == 8'b00100000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:332:62 */
  assign n1549 = n1546 | n1548;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:333:23 */
  assign n1551 = opc_opcode_q == 8'b00100001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:333:23 */
  assign n1552 = n1549 | n1551;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:333:36 */
  assign n1554 = opc_opcode_q == 8'b00110000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:333:36 */
  assign n1555 = n1552 | n1554;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:334:23 */
  assign n1557 = opc_opcode_q == 8'b00110001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:334:23 */
  assign n1558 = n1555 | n1557;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:338:7 */
  assign n1560 = opc_opcode_q == 8'b11011000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:338:23 */
  assign n1562 = opc_opcode_q == 8'b11011001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:338:23 */
  assign n1563 = n1560 | n1562;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:338:36 */
  assign n1565 = opc_opcode_q == 8'b11011010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:338:36 */
  assign n1566 = n1563 | n1565;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:338:49 */
  assign n1568 = opc_opcode_q == 8'b11011011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:338:49 */
  assign n1569 = n1566 | n1568;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:338:62 */
  assign n1571 = opc_opcode_q == 8'b11011100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:338:62 */
  assign n1572 = n1569 | n1571;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:339:23 */
  assign n1574 = opc_opcode_q == 8'b11011101;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:339:23 */
  assign n1575 = n1572 | n1574;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:339:36 */
  assign n1577 = opc_opcode_q == 8'b11011110;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:339:36 */
  assign n1578 = n1575 | n1577;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:339:49 */
  assign n1580 = opc_opcode_q == 8'b11011111;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:339:49 */
  assign n1581 = n1578 | n1580;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:339:62 */
  assign n1583 = opc_opcode_q == 8'b11010000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:339:62 */
  assign n1584 = n1581 | n1583;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:340:23 */
  assign n1586 = opc_opcode_q == 8'b11010001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:340:23 */
  assign n1587 = n1584 | n1586;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:344:7 */
  assign n1589 = opc_opcode_q == 8'b11010011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:133:5 */
  assign n1590 = {n1589, n1587, n1558, n1523, n1521, n1516, n1514, n1509, n1504, n1502, n1497, n1462, n1460, n1431, n1429, n1427, n1416, n1411, n1382, n1353, n1324, n1322, n1317, n1315, n1313, n1290, n1285, n1253, n1248, n1225, n1223, n1221, n1219, n1217, n1215, n1213, n1190, n1188, n1159, n1154};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:133:5 */
  always @*
    case (n1590)
      40'b1000000000000000000000000000000000000000: n1632 = 7'b0111010;
      40'b0100000000000000000000000000000000000000: n1632 = 7'b0111001;
      40'b0010000000000000000000000000000000000000: n1632 = 7'b0111000;
      40'b0001000000000000000000000000000000000000: n1632 = 7'b0110111;
      40'b0000100000000000000000000000000000000000: n1632 = 7'b0110110;
      40'b0000010000000000000000000000000000000000: n1632 = 7'b0110101;
      40'b0000001000000000000000000000000000000000: n1632 = 7'b0110010;
      40'b0000000100000000000000000000000000000000: n1632 = 7'b0110001;
      40'b0000000010000000000000000000000000000000: n1632 = 7'b0101111;
      40'b0000000001000000000000000000000000000000: n1632 = 7'b0101110;
      40'b0000000000100000000000000000000000000000: n1632 = 7'b0101101;
      40'b0000000000010000000000000000000000000000: n1632 = 7'b0101011;
      40'b0000000000001000000000000000000000000000: n1632 = 7'b0101010;
      40'b0000000000000100000000000000000000000000: n1632 = 7'b0101001;
      40'b0000000000000010000000000000000000000000: n1632 = 7'b0100111;
      40'b0000000000000001000000000000000000000000: n1632 = 7'b0100110;
      40'b0000000000000000100000000000000000000000: n1632 = 7'b0100101;
      40'b0000000000000000010000000000000000000000: n1632 = 7'b0100100;
      40'b0000000000000000001000000000000000000000: n1632 = 7'b0100011;
      40'b0000000000000000000100000000000000000000: n1632 = 7'b0100001;
      40'b0000000000000000000010000000000000000000: n1632 = 7'b0011111;
      40'b0000000000000000000001000000000000000000: n1632 = 7'b0011110;
      40'b0000000000000000000000100000000000000000: n1632 = 7'b0011101;
      40'b0000000000000000000000010000000000000000: n1632 = 7'b0011010;
      40'b0000000000000000000000001000000000000000: n1632 = 7'b0011001;
      40'b0000000000000000000000000100000000000000: n1632 = 7'b0010111;
      40'b0000000000000000000000000010000000000000: n1632 = 7'b0010100;
      40'b0000000000000000000000000001000000000000: n1632 = 7'b0010011;
      40'b0000000000000000000000000000100000000000: n1632 = 7'b0010001;
      40'b0000000000000000000000000000010000000000: n1632 = 7'b0001110;
      40'b0000000000000000000000000000001000000000: n1632 = 7'b0001101;
      40'b0000000000000000000000000000000100000000: n1632 = 7'b0001011;
      40'b0000000000000000000000000000000010000000: n1632 = 7'b0001010;
      40'b0000000000000000000000000000000001000000: n1632 = 7'b0001000;
      40'b0000000000000000000000000000000000100000: n1632 = 7'b0000111;
      40'b0000000000000000000000000000000000010000: n1632 = 7'b0000110;
      40'b0000000000000000000000000000000000001000: n1632 = 7'b0000100;
      40'b0000000000000000000000000000000000000100: n1632 = 7'b0000011;
      40'b0000000000000000000000000000000000000010: n1632 = 7'b0000010;
      40'b0000000000000000000000000000000000000001: n1632 = 7'b0000001;
      default: n1632 = 7'b0101001;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:133:5 */
  always @*
    case (n1590)
      40'b1000000000000000000000000000000000000000: n1654 = 1'b1;
      40'b0100000000000000000000000000000000000000: n1654 = 1'b0;
      40'b0010000000000000000000000000000000000000: n1654 = 1'b0;
      40'b0001000000000000000000000000000000000000: n1654 = 1'b0;
      40'b0000100000000000000000000000000000000000: n1654 = 1'b0;
      40'b0000010000000000000000000000000000000000: n1654 = 1'b0;
      40'b0000001000000000000000000000000000000000: n1654 = 1'b0;
      40'b0000000100000000000000000000000000000000: n1654 = 1'b0;
      40'b0000000010000000000000000000000000000000: n1654 = 1'b1;
      40'b0000000001000000000000000000000000000000: n1654 = 1'b1;
      40'b0000000000100000000000000000000000000000: n1654 = 1'b1;
      40'b0000000000010000000000000000000000000000: n1654 = 1'b1;
      40'b0000000000001000000000000000000000000000: n1654 = 1'b0;
      40'b0000000000000100000000000000000000000000: n1654 = 1'b0;
      40'b0000000000000010000000000000000000000000: n1654 = 1'b1;
      40'b0000000000000001000000000000000000000000: n1654 = 1'b1;
      40'b0000000000000000100000000000000000000000: n1654 = 1'b0;
      40'b0000000000000000010000000000000000000000: n1654 = 1'b1;
      40'b0000000000000000001000000000000000000000: n1654 = 1'b0;
      40'b0000000000000000000100000000000000000000: n1654 = 1'b0;
      40'b0000000000000000000010000000000000000000: n1654 = 1'b1;
      40'b0000000000000000000001000000000000000000: n1654 = 1'b1;
      40'b0000000000000000000000100000000000000000: n1654 = 1'b1;
      40'b0000000000000000000000010000000000000000: n1654 = 1'b1;
      40'b0000000000000000000000001000000000000000: n1654 = 1'b1;
      40'b0000000000000000000000000100000000000000: n1654 = 1'b1;
      40'b0000000000000000000000000010000000000000: n1654 = 1'b0;
      40'b0000000000000000000000000001000000000000: n1654 = 1'b1;
      40'b0000000000000000000000000000100000000000: n1654 = 1'b1;
      40'b0000000000000000000000000000010000000000: n1654 = 1'b0;
      40'b0000000000000000000000000000001000000000: n1654 = 1'b0;
      40'b0000000000000000000000000000000100000000: n1654 = 1'b0;
      40'b0000000000000000000000000000000010000000: n1654 = 1'b0;
      40'b0000000000000000000000000000000001000000: n1654 = 1'b0;
      40'b0000000000000000000000000000000000100000: n1654 = 1'b0;
      40'b0000000000000000000000000000000000010000: n1654 = 1'b1;
      40'b0000000000000000000000000000000000001000: n1654 = 1'b1;
      40'b0000000000000000000000000000000000000100: n1654 = 1'b0;
      40'b0000000000000000000000000000000000000010: n1654 = 1'b1;
      40'b0000000000000000000000000000000000000001: n1654 = 1'b0;
      default: n1654 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:128:14 */
  assign n1658 = {n1654, n1632};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:455:5 */
  assign n1659 = {n1084, n1074};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:455:5 */
  assign n1660 = n1087 ? n1658 : n1659;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:524:5 */
  assign n1662 = {n940, n931};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder_pack-p.vhd:524:5 */
  assign n1663 = n943 ? n1660 : n1662;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:320:14 */
  assign n1666 = ~res_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:332:40 */
  assign n1668 = mnemonic_rec_s[6:0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:329:9 */
  assign n1670 = opc_inj_int_s ? 8'b00010100 : opc_opcode_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:329:9 */
  assign n1671 = opc_inj_int_s ? mnemonic_q : n1668;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:327:9 */
  assign n1672 = opc_read_bus_s ? data_i : n1670;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:327:9 */
  assign n1673 = opc_read_bus_s ? mnemonic_q : n1671;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:341:39 */
  assign n1683 = mnemonic_rec_s[7]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:343:24 */
  assign n1685 = 1'b1 ? mnemonic_q : n1686;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:344:41 */
  assign n1686 = mnemonic_rec_s[6:0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:352:3 */
  t48_int_Brtl int_b (
    .clk_i(clk_i),
    .res_i(res_i),
    .en_clk_i(en_clk_i),
    .xtal_i(xtal_i),
    .xtal_en_i(xtal_en_i),
    .clk_mstate_i(clk_mstate_i),
    .jtf_executed_i(jtf_executed_s),
    .tim_overflow_i(tim_overflow_i),
    .en_tcnti_i(en_tcnti_s),
    .dis_tcnti_i(dis_tcnti_s),
    .int_n_i(int_n_i),
    .ale_i(ale_i),
    .last_cycle_i(last_cycle_s),
    .en_i_i(en_i_s),
    .dis_i_i(dis_i_s),
    .retr_executed_i(retr_executed_s),
    .int_executed_i(int_executed_s),
    .tf_o(tf_s),
    .ext_int_o(),
    .tim_int_o(tim_int_s),
    .int_pending_o(int_pending_s),
    .int_in_progress_o(int_in_progress_s));
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:378:19 */
  assign n1691 = ~opc_multi_cycle_s;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:379:38 */
  assign n1692 = clk_second_cycle_i & opc_multi_cycle_s;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:378:41 */
  assign n1693 = n1691 | n1692;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:412:26 */
  assign n1696 = ~clk_second_cycle_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:413:46 */
  assign n1697 = assert_psen_s & clk_second_cycle_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:412:49 */
  assign n1698 = n1696 | n1697;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:418:19 */
  assign n1699 = ~ea_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:419:16 */
  assign n1700 = ~int_pending_s;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:419:13 */
  assign n1703 = n1700 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:424:16 */
  assign n1704 = ~int_pending_s;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:424:13 */
  assign n1707 = n1704 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:418:11 */
  assign n1709 = n1699 ? n1703 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:418:11 */
  assign n1712 = n1699 ? 1'b0 : 1'b1;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:418:11 */
  assign n1714 = n1699 ? 1'b0 : n1707;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:417:9 */
  assign n1716 = n1698 ? n1709 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:417:9 */
  assign n1718 = n1698 ? n1712 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:417:9 */
  assign n1720 = n1698 ? n1714 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:432:12 */
  assign n1721 = ~clk_second_cycle_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:433:14 */
  assign n1722 = ~int_pending_s;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:433:11 */
  assign n1725 = n1722 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:433:11 */
  assign n1728 = n1722 ? 1'b0 : 1'b1;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:432:9 */
  assign n1730 = n1721 ? n1725 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:432:9 */
  assign n1732 = n1721 ? n1728 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:416:7 */
  assign n1734 = clk_mstate_i == 3'b000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:441:31 */
  assign n1735 = ~branch_taken_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:441:27 */
  assign n1736 = n1735 & n1698;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:442:12 */
  assign n1737 = ~int_pending_s;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:441:50 */
  assign n1738 = n1737 & n1736;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:441:9 */
  assign n1741 = n1738 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:440:7 */
  assign n1743 = clk_mstate_i == 3'b001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:447:9 */
  assign n1746 = n1698 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:446:7 */
  assign n1748 = clk_mstate_i == 3'b010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:460:14 */
  assign n1749 = ~clk_second_cycle_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:460:37 */
  assign n1750 = assert_psen_s & n1749;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:461:13 */
  assign n1751 = n1750 | last_cycle_s;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:459:23 */
  assign n1752 = n1751 & ea_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:459:9 */
  assign n1755 = n1752 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:459:9 */
  assign n1758 = n1752 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:459:9 */
  assign n1761 = n1752 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:458:7 */
  assign n1763 = clk_mstate_i == 3'b011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:469:28 */
  assign n1764 = n1698 | last_cycle_s;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:468:23 */
  assign n1765 = n1764 & ea_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:472:12 */
  assign n1766 = ~p2_output_exp_s;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:469:45 */
  assign n1767 = n1766 & n1765;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:474:12 */
  assign n1768 = ~movx_first_cycle_s;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:472:32 */
  assign n1769 = n1768 & n1767;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:468:9 */
  assign n1772 = n1769 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:467:7 */
  assign n1774 = clk_mstate_i == 3'b100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:415:5 */
  assign n1775 = {n1774, n1763, n1748, n1743, n1734};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:415:5 */
  always @*
    case (n1775)
      5'b10000: n1777 = 1'b0;
      5'b01000: n1777 = 1'b0;
      5'b00100: n1777 = 1'b0;
      5'b00010: n1777 = 1'b0;
      5'b00001: n1777 = n1716;
      default: n1777 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:415:5 */
  always @*
    case (n1775)
      5'b10000: n1780 = 1'b0;
      5'b01000: n1780 = n1755;
      5'b00100: n1780 = 1'b0;
      5'b00010: n1780 = 1'b0;
      5'b00001: n1780 = 1'b0;
      default: n1780 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:415:5 */
  always @*
    case (n1775)
      5'b10000: n1783 = 1'b0;
      5'b01000: n1783 = n1758;
      5'b00100: n1783 = 1'b0;
      5'b00010: n1783 = 1'b0;
      5'b00001: n1783 = 1'b0;
      default: n1783 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:415:5 */
  always @*
    case (n1775)
      5'b10000: n1786 = n1772;
      5'b01000: n1786 = n1761;
      5'b00100: n1786 = 1'b0;
      5'b00010: n1786 = 1'b0;
      5'b00001: n1786 = n1718;
      default: n1786 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:415:5 */
  always @*
    case (n1775)
      5'b10000: n1789 = 1'b0;
      5'b01000: n1789 = 1'b0;
      5'b00100: n1789 = 1'b0;
      5'b00010: n1789 = 1'b0;
      5'b00001: n1789 = n1730;
      default: n1789 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:415:5 */
  always @*
    case (n1775)
      5'b10000: n1792 = 1'b0;
      5'b01000: n1792 = 1'b0;
      5'b00100: n1792 = 1'b0;
      5'b00010: n1792 = 1'b0;
      5'b00001: n1792 = n1732;
      default: n1792 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:415:5 */
  always @*
    case (n1775)
      5'b10000: n1795 = 1'b0;
      5'b01000: n1795 = 1'b0;
      5'b00100: n1795 = 1'b0;
      5'b00010: n1795 = n1741;
      5'b00001: n1795 = 1'b0;
      default: n1795 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:415:5 */
  always @*
    case (n1775)
      5'b10000: n1798 = 1'b0;
      5'b01000: n1798 = 1'b0;
      5'b00100: n1798 = n1746;
      5'b00010: n1798 = 1'b0;
      5'b00001: n1798 = 1'b0;
      default: n1798 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:415:5 */
  always @*
    case (n1775)
      5'b10000: n1801 = 1'b0;
      5'b01000: n1801 = 1'b0;
      5'b00100: n1801 = 1'b0;
      5'b00010: n1801 = 1'b0;
      5'b00001: n1801 = n1720;
      default: n1801 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:639:5 */
  assign n1808 = int_in_progress_s ? 1'b0 : mb_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:646:8 */
  assign n1809 = ~clk_second_cycle_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:646:48 */
  assign n1811 = clk_mstate_i == 3'b001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:646:31 */
  assign n1812 = n1811 & n1809;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:648:22 */
  assign n1813 = opc_opcode_q[3]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:649:43 */
  assign n1814 = opc_opcode_q[2:0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:651:50 */
  assign n1815 = opc_opcode_q[0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:651:36 */
  assign n1817 = {2'b00, n1815};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:648:7 */
  assign n1818 = n1813 ? n1814 : n1817;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:221:10 */
  assign n1820 = n1819[7:3]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:646:5 */
  assign n1823 = n1812 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:646:5 */
  assign n1825 = {n1820, n1818};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:646:5 */
  assign n1827 = n1812 ? n1825 : 8'bX;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:646:5 */
  assign n1831 = n1812 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:667:28 */
  assign n1833 = opc_opcode_q[3]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:667:32 */
  assign n1834 = ~n1833;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:666:44 */
  assign n1836 = 1'b0 | n1834;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:666:13 */
  assign n1843 = n1836 ? 1'b1 : n1823;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:666:13 */
  assign n1846 = n1836 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:666:13 */
  assign n1849 = n1836 ? 2'b00 : 2'b01;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:665:11 */
  assign n1851 = clk_mstate_i == 3'b010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:672:11 */
  assign n1856 = clk_mstate_i == 3'b011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:679:28 */
  assign n1860 = opc_opcode_q[4]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:679:13 */
  assign n1863 = n1860 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:676:11 */
  assign n1865 = clk_mstate_i == 3'b100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:663:9 */
  assign n1866 = {n1865, n1856, n1851};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:663:9 */
  always @*
    case (n1866)
      3'b100: n1869 = 1'b1;
      3'b010: n1869 = 1'b0;
      3'b001: n1869 = 1'b0;
      default: n1869 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:663:9 */
  always @*
    case (n1866)
      3'b100: n1872 = 1'b0;
      3'b010: n1872 = 1'b1;
      3'b001: n1872 = 1'b0;
      default: n1872 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:663:9 */
  always @*
    case (n1866)
      3'b100: n1875 = 1'b1;
      3'b010: n1875 = 1'b0;
      3'b001: n1875 = 1'b0;
      default: n1875 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:663:9 */
  always @*
    case (n1866)
      3'b100: n1876 = n1823;
      3'b010: n1876 = n1823;
      3'b001: n1876 = n1843;
      default: n1876 = n1823;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:663:9 */
  always @*
    case (n1866)
      3'b100: n1879 = 1'b0;
      3'b010: n1879 = 1'b1;
      3'b001: n1879 = n1846;
      default: n1879 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:663:9 */
  always @*
    case (n1866)
      3'b100: n1882 = 4'b1010;
      3'b010: n1882 = 4'b1100;
      3'b001: n1882 = 4'b1100;
      default: n1882 = 4'b1100;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:663:9 */
  always @*
    case (n1866)
      3'b100: n1884 = n1863;
      3'b010: n1884 = 1'b0;
      3'b001: n1884 = 1'b0;
      default: n1884 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:663:9 */
  always @*
    case (n1866)
      3'b100: n1886 = 2'b01;
      3'b010: n1886 = 2'b01;
      3'b001: n1886 = n1849;
      default: n1886 = 2'b01;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:663:9 */
  always @*
    case (n1866)
      3'b100: n1888 = alu_carry_i;
      3'b010: n1888 = 1'b0;
      3'b001: n1888 = 1'b0;
      default: n1888 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:663:9 */
  always @*
    case (n1866)
      3'b100: n1891 = 1'b1;
      3'b010: n1891 = 1'b0;
      3'b001: n1891 = 1'b0;
      default: n1891 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:663:9 */
  always @*
    case (n1866)
      3'b100: n1894 = 1'b1;
      3'b010: n1894 = 1'b0;
      3'b001: n1894 = 1'b0;
      default: n1894 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:662:7 */
  assign n1896 = opc_mnemonic_s == 7'b0000001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:699:13 */
  assign n1898 = clk_mstate_i == 3'b000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:706:30 */
  assign n1902 = opc_opcode_q[4]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:706:15 */
  assign n1905 = n1902 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:703:13 */
  assign n1907 = clk_mstate_i == 3'b010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:697:11 */
  assign n1908 = {n1907, n1898};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:697:11 */
  always @*
    case (n1908)
      2'b10: n1911 = 1'b1;
      2'b01: n1911 = 1'b0;
      default: n1911 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:697:11 */
  always @*
    case (n1908)
      2'b10: n1914 = 1'b0;
      2'b01: n1914 = 1'b1;
      default: n1914 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:697:11 */
  always @*
    case (n1908)
      2'b10: n1917 = 1'b1;
      2'b01: n1917 = 1'b0;
      default: n1917 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:697:11 */
  always @*
    case (n1908)
      2'b10: n1920 = 4'b1010;
      2'b01: n1920 = 4'b1100;
      default: n1920 = 4'b1100;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:697:11 */
  always @*
    case (n1908)
      2'b10: n1922 = n1905;
      2'b01: n1922 = 1'b0;
      default: n1922 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:697:11 */
  always @*
    case (n1908)
      2'b10: n1924 = alu_carry_i;
      2'b01: n1924 = 1'b0;
      default: n1924 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:697:11 */
  always @*
    case (n1908)
      2'b10: n1927 = 1'b1;
      2'b01: n1927 = 1'b0;
      default: n1927 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:697:11 */
  always @*
    case (n1908)
      2'b10: n1930 = 1'b1;
      2'b01: n1930 = 1'b0;
      default: n1930 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:696:9 */
  assign n1932 = clk_second_cycle_i ? n1911 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:696:9 */
  assign n1934 = clk_second_cycle_i ? n1914 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:696:9 */
  assign n1936 = clk_second_cycle_i ? n1917 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:696:9 */
  assign n1938 = clk_second_cycle_i ? n1920 : 4'b1100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:696:9 */
  assign n1940 = clk_second_cycle_i ? n1922 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:696:9 */
  assign n1942 = clk_second_cycle_i ? n1924 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:696:9 */
  assign n1944 = clk_second_cycle_i ? n1927 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:696:9 */
  assign n1946 = clk_second_cycle_i ? n1930 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:693:7 */
  assign n1948 = opc_mnemonic_s == 7'b0000010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:727:28 */
  assign n1949 = opc_opcode_q[3]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:727:32 */
  assign n1950 = ~n1949;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:726:44 */
  assign n1952 = 1'b0 | n1950;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:726:13 */
  assign n1959 = n1952 ? 1'b1 : n1823;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:726:13 */
  assign n1962 = n1952 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:726:13 */
  assign n1965 = n1952 ? 2'b00 : 2'b01;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:725:11 */
  assign n1967 = clk_mstate_i == 3'b010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:732:11 */
  assign n1972 = clk_mstate_i == 3'b011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:736:11 */
  assign n1977 = clk_mstate_i == 3'b100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:723:9 */
  assign n1978 = {n1977, n1972, n1967};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:723:9 */
  always @*
    case (n1978)
      3'b100: n1981 = 1'b1;
      3'b010: n1981 = 1'b0;
      3'b001: n1981 = 1'b0;
      default: n1981 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:723:9 */
  always @*
    case (n1978)
      3'b100: n1984 = 1'b0;
      3'b010: n1984 = 1'b1;
      3'b001: n1984 = 1'b0;
      default: n1984 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:723:9 */
  always @*
    case (n1978)
      3'b100: n1987 = 1'b1;
      3'b010: n1987 = 1'b0;
      3'b001: n1987 = 1'b0;
      default: n1987 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:723:9 */
  always @*
    case (n1978)
      3'b100: n1988 = n1823;
      3'b010: n1988 = n1823;
      3'b001: n1988 = n1959;
      default: n1988 = n1823;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:723:9 */
  always @*
    case (n1978)
      3'b100: n1991 = 1'b0;
      3'b010: n1991 = 1'b1;
      3'b001: n1991 = n1962;
      default: n1991 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:723:9 */
  always @*
    case (n1978)
      3'b100: n1994 = 4'b0000;
      3'b010: n1994 = 4'b1100;
      3'b001: n1994 = 4'b1100;
      default: n1994 = 4'b1100;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:723:9 */
  always @*
    case (n1978)
      3'b100: n1996 = 2'b01;
      3'b010: n1996 = 2'b01;
      3'b001: n1996 = n1965;
      default: n1996 = 2'b01;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:722:7 */
  assign n1998 = opc_mnemonic_s == 7'b0000011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:751:13 */
  assign n2000 = clk_mstate_i == 3'b000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:755:13 */
  assign n2005 = clk_mstate_i == 3'b010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:749:11 */
  assign n2006 = {n2005, n2000};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:749:11 */
  always @*
    case (n2006)
      2'b10: n2009 = 1'b1;
      2'b01: n2009 = 1'b0;
      default: n2009 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:749:11 */
  always @*
    case (n2006)
      2'b10: n2012 = 1'b0;
      2'b01: n2012 = 1'b1;
      default: n2012 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:749:11 */
  always @*
    case (n2006)
      2'b10: n2015 = 1'b1;
      2'b01: n2015 = 1'b0;
      default: n2015 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:749:11 */
  always @*
    case (n2006)
      2'b10: n2018 = 4'b0000;
      2'b01: n2018 = 4'b1100;
      default: n2018 = 4'b1100;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:748:9 */
  assign n2020 = clk_second_cycle_i ? n2009 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:748:9 */
  assign n2022 = clk_second_cycle_i ? n2012 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:748:9 */
  assign n2024 = clk_second_cycle_i ? n2015 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:748:9 */
  assign n2026 = clk_second_cycle_i ? n2018 : 4'b1100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:745:7 */
  assign n2028 = opc_mnemonic_s == 7'b0000100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:769:12 */
  assign n2029 = ~clk_second_cycle_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:771:27 */
  assign n2031 = clk_mstate_i == 3'b100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:772:28 */
  assign n2032 = opc_opcode_q[1:0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:772:41 */
  assign n2034 = n2032 == 2'b00;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:774:31 */
  assign n2035 = opc_opcode_q[1]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:774:35 */
  assign n2036 = ~n2035;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:774:13 */
  assign n2039 = n2036 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:774:13 */
  assign n2042 = n2036 ? 1'b0 : 1'b1;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:774:13 */
  assign n2045 = n2036 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:774:13 */
  assign n2048 = n2036 ? 1'b0 : 1'b1;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:772:13 */
  assign n2050 = n2034 ? 1'b0 : n2039;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:772:13 */
  assign n2052 = n2034 ? 1'b0 : n2042;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:772:13 */
  assign n2054 = n2034 ? 1'b0 : n2045;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:772:13 */
  assign n2056 = n2034 ? 1'b0 : n2048;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:772:13 */
  assign n2059 = n2034 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:771:11 */
  assign n2062 = n2031 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:771:11 */
  assign n2064 = n2031 ? n2050 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:771:11 */
  assign n2066 = n2031 ? n2052 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:771:11 */
  assign n2068 = n2031 ? n2054 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:771:11 */
  assign n2070 = n2031 ? n2056 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:771:11 */
  assign n2072 = n2031 ? n2059 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:789:13 */
  assign n2074 = clk_mstate_i == 3'b000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:794:13 */
  assign n2076 = clk_mstate_i == 3'b001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:803:30 */
  assign n2077 = opc_opcode_q[1:0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:803:43 */
  assign n2079 = n2077 == 2'b00;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:805:33 */
  assign n2080 = opc_opcode_q[1]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:805:37 */
  assign n2081 = ~n2080;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:805:15 */
  assign n2084 = n2081 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:805:15 */
  assign n2087 = n2081 ? 1'b0 : 1'b1;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:803:15 */
  assign n2090 = n2079 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:803:15 */
  assign n2092 = n2079 ? 1'b0 : n2084;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:803:15 */
  assign n2094 = n2079 ? 1'b0 : n2087;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:799:13 */
  assign n2096 = clk_mstate_i == 3'b010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:786:11 */
  assign n2097 = {n2096, n2076, n2074};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:786:11 */
  always @*
    case (n2097)
      3'b100: n2101 = 1'b0;
      3'b010: n2101 = 1'b1;
      3'b001: n2101 = 1'b1;
      default: n2101 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:786:11 */
  always @*
    case (n2097)
      3'b100: n2105 = 1'b1;
      3'b010: n2105 = 1'b1;
      3'b001: n2105 = 1'b0;
      default: n2105 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:786:11 */
  always @*
    case (n2097)
      3'b100: n2107 = n2090;
      3'b010: n2107 = 1'b0;
      3'b001: n2107 = 1'b0;
      default: n2107 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:786:11 */
  always @*
    case (n2097)
      3'b100: n2109 = n2092;
      3'b010: n2109 = 1'b0;
      3'b001: n2109 = 1'b0;
      default: n2109 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:786:11 */
  always @*
    case (n2097)
      3'b100: n2111 = n2094;
      3'b010: n2111 = 1'b0;
      3'b001: n2111 = 1'b0;
      default: n2111 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:786:11 */
  always @*
    case (n2097)
      3'b100: n2114 = 4'b0000;
      3'b010: n2114 = 4'b1100;
      3'b001: n2114 = 4'b1100;
      default: n2114 = 4'b1100;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:769:9 */
  assign n2116 = n2029 ? 1'b0 : n2101;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:769:9 */
  assign n2118 = n2029 ? n2062 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:769:9 */
  assign n2120 = n2029 ? 1'b0 : n2105;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:769:9 */
  assign n2122 = n2029 ? 1'b0 : n2107;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:769:9 */
  assign n2124 = n2029 ? 1'b0 : n2109;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:769:9 */
  assign n2126 = n2029 ? n2064 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:769:9 */
  assign n2128 = n2029 ? 1'b0 : n2111;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:769:9 */
  assign n2130 = n2029 ? n2066 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:769:9 */
  assign n2132 = n2029 ? 4'b1100 : n2114;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:769:9 */
  assign n2134 = n2029 ? n2068 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:769:9 */
  assign n2136 = n2029 ? n2070 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:769:9 */
  assign n2138 = n2029 ? n2072 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:766:7 */
  assign n2140 = opc_mnemonic_s == 7'b0000101;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:822:12 */
  assign n2141 = ~clk_second_cycle_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:836:18 */
  assign n2142 = ~int_pending_s;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:836:36 */
  assign n2144 = 1'b1 & n2142;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:836:15 */
  assign n2147 = n2144 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:826:13 */
  assign n2149 = clk_mstate_i == 3'b010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:841:13 */
  assign n2151 = clk_mstate_i == 3'b011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:847:13 */
  assign n2153 = clk_mstate_i == 3'b100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:823:11 */
  assign n2154 = {n2153, n2151, n2149};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:823:11 */
  always @*
    case (n2154)
      3'b100: n2157 = 1'b1;
      3'b010: n2157 = n1823;
      3'b001: n2157 = 1'b1;
      default: n2157 = n1823;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:823:11 */
  always @*
    case (n2154)
      3'b100: n2160 = 1'b0;
      3'b010: n2160 = 1'b1;
      3'b001: n2160 = 1'b0;
      default: n2160 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:823:11 */
  always @*
    case (n2154)
      3'b100: n2163 = 1'b1;
      3'b010: n2163 = 1'b0;
      3'b001: n2163 = 1'b0;
      default: n2163 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:823:11 */
  always @*
    case (n2154)
      3'b100: n2166 = 1'b1;
      3'b010: n2166 = 1'b0;
      3'b001: n2166 = 1'b0;
      default: n2166 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:823:11 */
  always @*
    case (n2154)
      3'b100: n2169 = 1'b0;
      3'b010: n2169 = 1'b0;
      3'b001: n2169 = 1'b1;
      default: n2169 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:823:11 */
  always @*
    case (n2154)
      3'b100: n2173 = 2'b11;
      3'b010: n2173 = 2'b01;
      3'b001: n2173 = 2'b10;
      default: n2173 = 2'b01;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:823:11 */
  always @*
    case (n2154)
      3'b100: n2176 = 1'b1;
      3'b010: n2176 = 1'b0;
      3'b001: n2176 = 1'b0;
      default: n2176 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:823:11 */
  always @*
    case (n2154)
      3'b100: n2178 = 1'b0;
      3'b010: n2178 = 1'b0;
      3'b001: n2178 = n2147;
      default: n2178 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:823:11 */
  always @*
    case (n2154)
      3'b100: n2182 = 1'b1;
      3'b010: n2182 = 1'b1;
      3'b001: n2182 = 1'b0;
      default: n2182 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:870:17 */
  assign n2189 = tim_int_s ? 1'b0 : 1'b1;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:221:10 */
  assign n2190 = n2184[2]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:870:17 */
  assign n2191 = tim_int_s ? 1'b1 : n2190;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:221:10 */
  assign n2192 = n2184[7:3]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:866:15 */
  assign n2194 = int_pending_s ? n2189 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:866:15 */
  assign n2195 = {n2192, n2191, 2'b11};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:866:15 */
  assign n2196 = int_pending_s ? n2195 : n1827;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:866:15 */
  assign n2198 = int_pending_s ? 1'b1 : n1831;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:863:13 */
  assign n2200 = clk_mstate_i == 3'b000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:881:18 */
  assign n2201 = ~int_pending_s;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:883:46 */
  assign n2203 = {4'b0000, n1808};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:883:67 */
  assign n2204 = opc_opcode_q[7:5]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:883:53 */
  assign n2205 = {n2203, n2204};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:881:15 */
  assign n2207 = n2201 ? n2205 : 8'b00000000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:881:15 */
  assign n2210 = n2201 ? 1'b0 : 1'b1;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:878:13 */
  assign n2212 = clk_mstate_i == 3'b001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:861:11 */
  assign n2213 = {n2212, n2200};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:861:11 */
  always @*
    case (n2213)
      2'b10: n2215 = 1'b0;
      2'b01: n2215 = n2194;
      default: n2215 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:861:11 */
  always @*
    case (n2213)
      2'b10: n2218 = 1'b0;
      2'b01: n2218 = 1'b1;
      default: n2218 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:861:11 */
  always @*
    case (n2213)
      2'b10: n2221 = 1'b1;
      2'b01: n2221 = 1'b0;
      default: n2221 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:861:11 */
  always @*
    case (n2213)
      2'b10: n2224 = 1'b0;
      2'b01: n2224 = 1'b1;
      default: n2224 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:861:11 */
  always @*
    case (n2213)
      2'b10: n2225 = n2207;
      2'b01: n2225 = n2196;
      default: n2225 = n1827;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:861:11 */
  always @*
    case (n2213)
      2'b10: n2227 = 1'b1;
      2'b01: n2227 = n2198;
      default: n2227 = n1831;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:861:11 */
  always @*
    case (n2213)
      2'b10: n2229 = n2210;
      2'b01: n2229 = 1'b0;
      default: n2229 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:822:9 */
  assign n2231 = n2141 ? 1'b0 : n2215;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:822:9 */
  assign n2232 = n2141 ? n2157 : n1823;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:822:9 */
  assign n2234 = n2141 ? 1'b0 : n2218;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:822:9 */
  assign n2236 = n2141 ? n2160 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:822:9 */
  assign n2238 = n2141 ? 1'b0 : n2221;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:822:9 */
  assign n2240 = n2141 ? n2163 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:822:9 */
  assign n2242 = n2141 ? n2166 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:822:9 */
  assign n2244 = n2141 ? n2169 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:822:9 */
  assign n2246 = n2141 ? n2173 : 2'b01;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:822:9 */
  assign n2248 = n2141 ? n2176 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:822:9 */
  assign n2250 = n2141 ? 1'b0 : n2224;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:822:9 */
  assign n2252 = n2141 ? n2178 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:822:9 */
  assign n2253 = n2141 ? n1827 : n2225;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:822:9 */
  assign n2254 = n2141 ? n1831 : n2227;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:822:9 */
  assign n2256 = n2141 ? n2182 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:822:9 */
  assign n2258 = n2141 ? 1'b0 : n2229;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:819:7 */
  assign n2260 = opc_mnemonic_s == 7'b0000110;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:900:25 */
  assign n2262 = clk_mstate_i == 3'b010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:900:9 */
  assign n2265 = n2262 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:900:9 */
  assign n2268 = n2262 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:900:9 */
  assign n2271 = n2262 ? 4'b0100 : 4'b1100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:898:7 */
  assign n2273 = opc_mnemonic_s == 7'b0000111;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:909:25 */
  assign n2275 = clk_mstate_i == 3'b010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:909:9 */
  assign n2278 = n2275 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:907:7 */
  assign n2280 = opc_mnemonic_s == 7'b0001000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:917:25 */
  assign n2282 = clk_mstate_i == 3'b010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:918:26 */
  assign n2283 = opc_opcode_q[5]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:918:30 */
  assign n2284 = ~n2283;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:918:11 */
  assign n2287 = n2284 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:918:11 */
  assign n2290 = n2284 ? 1'b0 : 1'b1;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:917:9 */
  assign n2292 = n2282 ? n2287 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:917:9 */
  assign n2294 = n2282 ? n2290 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:915:7 */
  assign n2296 = opc_mnemonic_s == 7'b0001001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:930:25 */
  assign n2298 = clk_mstate_i == 3'b010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:930:9 */
  assign n2301 = n2298 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:930:9 */
  assign n2304 = n2298 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:930:9 */
  assign n2307 = n2298 ? 4'b0011 : 4'b1100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:928:7 */
  assign n2309 = opc_mnemonic_s == 7'b0001010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:939:25 */
  assign n2311 = clk_mstate_i == 3'b010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:940:33 */
  assign n2312 = ~psw_carry_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:939:9 */
  assign n2314 = n2311 ? n2312 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:939:9 */
  assign n2317 = n2311 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:937:7 */
  assign n2319 = opc_mnemonic_s == 7'b0001011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:947:25 */
  assign n2321 = clk_mstate_i == 3'b010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:948:26 */
  assign n2322 = opc_opcode_q[5]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:948:30 */
  assign n2323 = ~n2322;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:949:35 */
  assign n2324 = ~psw_f0_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:948:11 */
  assign n2326 = n2323 ? n2324 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:948:11 */
  assign n2329 = n2323 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:948:11 */
  assign n2332 = n2323 ? 1'b0 : 1'b1;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:947:9 */
  assign n2334 = n2321 ? n2326 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:947:9 */
  assign n2336 = n2321 ? n2329 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:947:9 */
  assign n2338 = n2321 ? n2332 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:945:7 */
  assign n2340 = opc_mnemonic_s == 7'b0001100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:963:11 */
  assign n2342 = clk_mstate_i == 3'b010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:969:38 */
  assign n2343 = psw_aux_carry_i | alu_da_overflow_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:969:13 */
  assign n2346 = n2343 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:969:13 */
  assign n2349 = n2343 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:968:11 */
  assign n2351 = clk_mstate_i == 3'b011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:983:13 */
  assign n2354 = alu_da_overflow_i ? 4'b1010 : 4'b1100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:983:13 */
  assign n2356 = alu_da_overflow_i ? alu_carry_i : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:980:11 */
  assign n2358 = clk_mstate_i == 3'b100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:961:9 */
  assign n2359 = {n2358, n2351, n2342};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:961:9 */
  always @*
    case (n2359)
      3'b100: n2362 = 1'b1;
      3'b010: n2362 = 1'b0;
      3'b001: n2362 = 1'b0;
      default: n2362 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:961:9 */
  always @*
    case (n2359)
      3'b100: n2364 = 1'b0;
      3'b010: n2364 = n2346;
      3'b001: n2364 = 1'b0;
      default: n2364 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:961:9 */
  always @*
    case (n2359)
      3'b100: n2367 = 1'b1;
      3'b010: n2367 = n2349;
      3'b001: n2367 = 1'b0;
      default: n2367 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:961:9 */
  always @*
    case (n2359)
      3'b100: n2369 = n2354;
      3'b010: n2369 = 4'b1010;
      3'b001: n2369 = 4'b1010;
      default: n2369 = 4'b1010;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:961:9 */
  always @*
    case (n2359)
      3'b100: n2373 = 1'b1;
      3'b010: n2373 = 1'b0;
      3'b001: n2373 = 1'b0;
      default: n2373 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:961:9 */
  always @*
    case (n2359)
      3'b100: n2376 = 1'b0;
      3'b010: n2376 = 1'b0;
      3'b001: n2376 = 1'b1;
      default: n2376 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:961:9 */
  always @*
    case (n2359)
      3'b100: n2379 = 1'b0;
      3'b010: n2379 = 1'b1;
      3'b001: n2379 = 1'b0;
      default: n2379 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:961:9 */
  always @*
    case (n2359)
      3'b100: n2381 = n2356;
      3'b010: n2381 = 1'b0;
      3'b001: n2381 = 1'b0;
      default: n2381 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:961:9 */
  always @*
    case (n2359)
      3'b100: n2384 = 1'b1;
      3'b010: n2384 = 1'b0;
      3'b001: n2384 = 1'b0;
      default: n2384 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:958:7 */
  assign n2386 = opc_mnemonic_s == 7'b0001101;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1003:28 */
  assign n2387 = opc_opcode_q[6]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1003:13 */
  assign n2390 = n2387 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1003:13 */
  assign n2393 = n2387 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1001:11 */
  assign n2395 = clk_mstate_i == 3'b011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1012:28 */
  assign n2396 = opc_opcode_q[6]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1012:32 */
  assign n2397 = ~n2396;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1012:13 */
  assign n2400 = n2397 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1012:13 */
  assign n2403 = n2397 ? 1'b0 : 1'b1;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1008:11 */
  assign n2405 = clk_mstate_i == 3'b100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1000:9 */
  assign n2406 = {n2405, n2395};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1000:9 */
  always @*
    case (n2406)
      2'b10: n2408 = n2400;
      2'b01: n2408 = 1'b0;
      default: n2408 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1000:9 */
  always @*
    case (n2406)
      2'b10: n2410 = 1'b0;
      2'b01: n2410 = n2390;
      default: n2410 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1000:9 */
  always @*
    case (n2406)
      2'b10: n2413 = 1'b1;
      2'b01: n2413 = 1'b0;
      default: n2413 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1000:9 */
  always @*
    case (n2406)
      2'b10: n2415 = 1'b0;
      2'b01: n2415 = n2393;
      default: n2415 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1000:9 */
  always @*
    case (n2406)
      2'b10: n2418 = 4'b1000;
      2'b01: n2418 = 4'b1100;
      default: n2418 = 4'b1100;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1000:9 */
  always @*
    case (n2406)
      2'b10: n2420 = n2403;
      2'b01: n2420 = 1'b0;
      default: n2420 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:999:7 */
  assign n2422 = opc_mnemonic_s == 7'b0001110;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1027:25 */
  assign n2424 = clk_mstate_i == 3'b010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1028:26 */
  assign n2425 = opc_opcode_q[4]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1028:11 */
  assign n2428 = n2425 ? 1'b0 : 1'b1;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1028:11 */
  assign n2431 = n2425 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1027:9 */
  assign n2433 = n2424 ? n2428 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1027:9 */
  assign n2435 = n2424 ? n2431 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1026:7 */
  assign n2437 = opc_mnemonic_s == 7'b0001111;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1037:25 */
  assign n2439 = clk_mstate_i == 3'b010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1038:26 */
  assign n2440 = opc_opcode_q[4]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1038:11 */
  assign n2443 = n2440 ? 1'b0 : 1'b1;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1038:11 */
  assign n2446 = n2440 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1037:9 */
  assign n2448 = n2439 ? n2443 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1037:9 */
  assign n2450 = n2439 ? n2446 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1036:7 */
  assign n2452 = opc_mnemonic_s == 7'b0010000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1049:12 */
  assign n2453 = ~clk_second_cycle_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1052:13 */
  assign n2455 = clk_mstate_i == 3'b011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1058:13 */
  assign n2458 = clk_mstate_i == 3'b100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1050:11 */
  assign n2459 = {n2458, n2455};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1050:11 */
  always @*
    case (n2459)
      2'b10: n2462 = 1'b0;
      2'b01: n2462 = 1'b1;
      default: n2462 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1050:11 */
  always @*
    case (n2459)
      2'b10: n2465 = 1'b1;
      2'b01: n2465 = 1'b0;
      default: n2465 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1050:11 */
  always @*
    case (n2459)
      2'b10: n2468 = 1'b0;
      2'b01: n2468 = 1'b1;
      default: n2468 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1050:11 */
  always @*
    case (n2459)
      2'b10: n2471 = 4'b1000;
      2'b01: n2471 = 4'b1100;
      default: n2471 = 4'b1100;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1050:11 */
  always @*
    case (n2459)
      2'b10: n2474 = 1'b1;
      2'b01: n2474 = 1'b0;
      default: n2474 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1050:11 */
  always @*
    case (n2459)
      2'b10: n2477 = 4'b0001;
      2'b01: n2477 = 4'b0000;
      default: n2477 = 4'b0000;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:133:5 */
  assign n2478 = opc_opcode_q[5]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1050:11 */
  always @*
    case (n2459)
      2'b10: n2479 = 1'b0;
      2'b01: n2479 = n2478;
      default: n2479 = n2478;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1050:11 */
  always @*
    case (n2459)
      2'b10: n2482 = 1'b1;
      2'b01: n2482 = 1'b0;
      default: n2482 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1075:27 */
  assign n2484 = clk_mstate_i == 3'b000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1075:37 */
  assign n2485 = cnd_take_branch_i & n2484;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1075:11 */
  assign n2491 = n2485 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1075:11 */
  assign n2494 = n2485 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1049:9 */
  assign n2496 = n2453 ? n2462 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1049:9 */
  assign n2498 = n2453 ? n2465 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1049:9 */
  assign n2500 = n2453 ? n2468 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1049:9 */
  assign n2502 = n2453 ? 1'b0 : n2491;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1049:9 */
  assign n2504 = n2453 ? n2471 : 4'b1100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1049:9 */
  assign n2506 = n2453 ? n2474 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1049:9 */
  assign n2508 = n2453 ? n2477 : 4'b0000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:133:5 */
  assign n2509 = opc_opcode_q[5]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1049:9 */
  assign n2510 = n2453 ? n2479 : n2509;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1049:9 */
  assign n2512 = n2453 ? 1'b0 : n2494;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1049:9 */
  assign n2514 = n2453 ? n2482 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1046:7 */
  assign n2516 = opc_mnemonic_s == 7'b0010001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1083:25 */
  assign n2518 = clk_mstate_i == 3'b011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1084:26 */
  assign n2519 = opc_opcode_q[4]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1084:30 */
  assign n2520 = ~n2519;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1084:11 */
  assign n2523 = n2520 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1084:11 */
  assign n2526 = n2520 ? 1'b0 : 1'b1;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1083:9 */
  assign n2528 = n2518 ? n2523 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1083:9 */
  assign n2530 = n2518 ? n2526 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1082:7 */
  assign n2532 = opc_mnemonic_s == 7'b0111111;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1093:25 */
  assign n2534 = clk_mstate_i == 3'b010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1093:9 */
  assign n2537 = n2534 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1092:7 */
  assign n2539 = opc_mnemonic_s == 7'b0010010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1100:48 */
  assign n2541 = clk_mstate_i == 3'b001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1100:31 */
  assign n2542 = n2541 & clk_second_cycle_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1103:26 */
  assign n2543 = opc_opcode_q[1]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1103:30 */
  assign n2544 = ~n2543;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1103:11 */
  assign n2547 = n2544 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1103:11 */
  assign n2550 = n2544 ? 1'b0 : 1'b1;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1100:9 */
  assign n2553 = n2542 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1100:9 */
  assign n2555 = n2542 ? n2547 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1100:9 */
  assign n2557 = n2542 ? n2550 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1098:7 */
  assign n2559 = opc_mnemonic_s == 7'b0010011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1113:25 */
  assign n2561 = clk_mstate_i == 3'b011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1113:9 */
  assign n2564 = n2561 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1113:9 */
  assign n2567 = n2561 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1111:7 */
  assign n2569 = opc_mnemonic_s == 7'b0111011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1122:48 */
  assign n2571 = clk_mstate_i == 3'b001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1122:31 */
  assign n2572 = n2571 & clk_second_cycle_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1122:9 */
  assign n2575 = n2572 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1122:9 */
  assign n2578 = n2572 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1120:7 */
  assign n2580 = opc_mnemonic_s == 7'b1000001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1132:48 */
  assign n2582 = clk_mstate_i == 3'b001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1132:31 */
  assign n2583 = n2582 & clk_second_cycle_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1132:9 */
  assign n2586 = n2583 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1132:9 */
  assign n2589 = n2583 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1128:7 */
  assign n2591 = opc_mnemonic_s == 7'b0010101;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1144:28 */
  assign n2592 = opc_opcode_q[3]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1144:32 */
  assign n2593 = ~n2592;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1143:44 */
  assign n2595 = 1'b0 | n2593;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1143:13 */
  assign n2602 = n2595 ? 1'b1 : n1823;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1143:13 */
  assign n2605 = n2595 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1143:13 */
  assign n2608 = n2595 ? 2'b00 : 2'b01;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1142:11 */
  assign n2610 = clk_mstate_i == 3'b010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1150:28 */
  assign n2611 = opc_opcode_q[3:2]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1150:41 */
  assign n2613 = n2611 != 2'b01;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1150:13 */
  assign n2616 = n2613 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1150:13 */
  assign n2619 = n2613 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1148:11 */
  assign n2621 = clk_mstate_i == 3'b011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1159:28 */
  assign n2622 = opc_opcode_q[3:2]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1159:41 */
  assign n2624 = n2622 == 2'b01;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1159:13 */
  assign n2627 = n2624 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1159:13 */
  assign n2630 = n2624 ? 1'b0 : 1'b1;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1155:11 */
  assign n2632 = clk_mstate_i == 3'b100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1140:9 */
  assign n2633 = {n2632, n2621, n2610};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1140:9 */
  always @*
    case (n2633)
      3'b100: n2635 = n2627;
      3'b010: n2635 = 1'b0;
      3'b001: n2635 = 1'b0;
      default: n2635 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1140:9 */
  always @*
    case (n2633)
      3'b100: n2637 = 1'b0;
      3'b010: n2637 = n2616;
      3'b001: n2637 = 1'b0;
      default: n2637 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1140:9 */
  always @*
    case (n2633)
      3'b100: n2640 = 1'b1;
      3'b010: n2640 = 1'b0;
      3'b001: n2640 = 1'b0;
      default: n2640 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1140:9 */
  always @*
    case (n2633)
      3'b100: n2641 = n1823;
      3'b010: n2641 = n1823;
      3'b001: n2641 = n2602;
      default: n2641 = n1823;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1140:9 */
  always @*
    case (n2633)
      3'b100: n2643 = 1'b0;
      3'b010: n2643 = n2619;
      3'b001: n2643 = n2605;
      default: n2643 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1140:9 */
  always @*
    case (n2633)
      3'b100: n2646 = 4'b1001;
      3'b010: n2646 = 4'b1100;
      3'b001: n2646 = 4'b1100;
      default: n2646 = 4'b1100;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1140:9 */
  always @*
    case (n2633)
      3'b100: n2648 = 2'b01;
      3'b010: n2648 = 2'b01;
      3'b001: n2648 = n2608;
      default: n2648 = 2'b01;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1140:9 */
  always @*
    case (n2633)
      3'b100: n2650 = n2630;
      3'b010: n2650 = 1'b0;
      3'b001: n2650 = 1'b0;
      default: n2650 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1139:7 */
  assign n2652 = opc_mnemonic_s == 7'b0010100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1177:12 */
  assign n2653 = ~clk_second_cycle_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1179:27 */
  assign n2655 = clk_mstate_i == 3'b010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1179:11 */
  assign n2658 = n2655 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1179:11 */
  assign n2661 = n2655 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1188:27 */
  assign n2663 = clk_mstate_i == 3'b000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1188:37 */
  assign n2664 = cnd_take_branch_i & n2663;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1188:11 */
  assign n2670 = n2664 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1188:11 */
  assign n2673 = n2664 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1177:9 */
  assign n2675 = n2653 ? n2658 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1177:9 */
  assign n2677 = n2653 ? 1'b0 : n2670;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1177:9 */
  assign n2679 = n2653 ? n2661 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1177:9 */
  assign n2681 = n2653 ? 1'b0 : n2673;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1173:7 */
  assign n2683 = opc_mnemonic_s == 7'b0010110;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1199:12 */
  assign n2684 = ~clk_second_cycle_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1201:27 */
  assign n2686 = clk_mstate_i == 3'b010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1203:48 */
  assign n2687 = opc_opcode_q[4]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1201:11 */
  assign n2690 = n2686 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:133:5 */
  assign n2691 = opc_opcode_q[5]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1199:9 */
  assign n2692 = n2710 ? n2687 : n2691;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1209:27 */
  assign n2694 = clk_mstate_i == 3'b000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1209:37 */
  assign n2695 = cnd_take_branch_i & n2694;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1209:11 */
  assign n2701 = n2695 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1209:11 */
  assign n2704 = n2695 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1199:9 */
  assign n2706 = n2684 ? 1'b0 : n2701;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1199:9 */
  assign n2708 = n2684 ? n2690 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1199:9 */
  assign n2710 = n2686 & n2684;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1199:9 */
  assign n2712 = n2684 ? 1'b0 : n2704;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1195:7 */
  assign n2714 = opc_mnemonic_s == 7'b0010111;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1219:12 */
  assign n2715 = ~clk_second_cycle_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1221:27 */
  assign n2717 = clk_mstate_i == 3'b010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1223:28 */
  assign n2718 = opc_opcode_q[7]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1223:13 */
  assign n2721 = n2718 ? 4'b0011 : 4'b0100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1221:11 */
  assign n2724 = n2717 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1221:11 */
  assign n2726 = n2717 ? n2721 : 4'b0000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1236:27 */
  assign n2728 = clk_mstate_i == 3'b000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1236:37 */
  assign n2729 = cnd_take_branch_i & n2728;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1236:11 */
  assign n2735 = n2729 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1236:11 */
  assign n2738 = n2729 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1219:9 */
  assign n2740 = n2715 ? 1'b0 : n2735;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1219:9 */
  assign n2742 = n2715 ? n2724 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1219:9 */
  assign n2744 = n2715 ? n2726 : 4'b0000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1219:9 */
  assign n2746 = n2715 ? 1'b0 : n2738;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1216:7 */
  assign n2748 = opc_mnemonic_s == 7'b0011000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1250:13 */
  assign n2750 = clk_mstate_i == 3'b000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1256:40 */
  assign n2752 = {4'b0000, n1808};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1256:61 */
  assign n2753 = opc_opcode_q[7:5]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1256:47 */
  assign n2754 = {n2752, n2753};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1255:13 */
  assign n2756 = clk_mstate_i == 3'b001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1248:11 */
  assign n2757 = {n2756, n2750};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1248:11 */
  always @*
    case (n2757)
      2'b10: n2760 = 1'b0;
      2'b01: n2760 = 1'b1;
      default: n2760 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1248:11 */
  always @*
    case (n2757)
      2'b10: n2763 = 1'b1;
      2'b01: n2763 = 1'b0;
      default: n2763 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1248:11 */
  always @*
    case (n2757)
      2'b10: n2766 = 1'b0;
      2'b01: n2766 = 1'b1;
      default: n2766 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1248:11 */
  always @*
    case (n2757)
      2'b10: n2767 = n2754;
      2'b01: n2767 = n1827;
      default: n2767 = n1827;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1248:11 */
  always @*
    case (n2757)
      2'b10: n2769 = 1'b1;
      2'b01: n2769 = n1831;
      default: n2769 = n1831;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1247:9 */
  assign n2771 = clk_second_cycle_i ? n2760 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1247:9 */
  assign n2773 = clk_second_cycle_i ? n2763 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1247:9 */
  assign n2775 = clk_second_cycle_i ? n2766 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1247:9 */
  assign n2776 = clk_second_cycle_i ? n2767 : n1827;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1247:9 */
  assign n2777 = clk_second_cycle_i ? n2769 : n1831;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1244:7 */
  assign n2779 = opc_mnemonic_s == 7'b0011001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1271:12 */
  assign n2780 = ~clk_second_cycle_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1274:27 */
  assign n2782 = clk_mstate_i == 3'b010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1274:11 */
  assign n2785 = n2782 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1274:11 */
  assign n2788 = n2782 ? 2'b01 : 2'b00;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1280:27 */
  assign n2790 = clk_mstate_i == 3'b000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1280:11 */
  assign n2793 = n2790 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1280:11 */
  assign n2796 = n2790 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1271:9 */
  assign n2798 = n2780 ? n2785 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1271:9 */
  assign n2800 = n2780 ? 1'b0 : n2793;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1271:9 */
  assign n2802 = n2780 ? n2788 : 2'b00;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1271:9 */
  assign n2804 = n2780 ? 1'b0 : n2796;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1268:7 */
  assign n2806 = opc_mnemonic_s == 7'b0011010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1293:12 */
  assign n2807 = ~clk_second_cycle_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1295:27 */
  assign n2809 = clk_mstate_i == 3'b010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1295:11 */
  assign n2812 = n2809 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1302:27 */
  assign n2814 = clk_mstate_i == 3'b000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1302:37 */
  assign n2815 = cnd_take_branch_i & n2814;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1302:11 */
  assign n2821 = n2815 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1302:11 */
  assign n2824 = n2815 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1293:9 */
  assign n2826 = n2807 ? 1'b0 : n2821;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1293:9 */
  assign n2828 = n2807 ? n2812 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1293:9 */
  assign n2830 = n2807 ? 1'b0 : n2824;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1289:7 */
  assign n2832 = opc_mnemonic_s == 7'b0011011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1313:12 */
  assign n2833 = ~clk_second_cycle_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1315:27 */
  assign n2835 = clk_mstate_i == 3'b010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1315:11 */
  assign n2838 = n2835 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1322:27 */
  assign n2840 = clk_mstate_i == 3'b000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1322:37 */
  assign n2841 = cnd_take_branch_i & n2840;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1322:11 */
  assign n2847 = n2841 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1322:11 */
  assign n2850 = n2841 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1313:9 */
  assign n2852 = n2833 ? 1'b0 : n2847;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1313:9 */
  assign n2854 = n2833 ? n2838 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1313:9 */
  assign n2856 = n2833 ? 1'b0 : n2850;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1309:7 */
  assign n2858 = opc_mnemonic_s == 7'b0111101;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1333:12 */
  assign n2859 = ~clk_second_cycle_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1335:27 */
  assign n2861 = clk_mstate_i == 3'b010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1335:11 */
  assign n2864 = n2861 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1342:27 */
  assign n2866 = clk_mstate_i == 3'b000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1342:37 */
  assign n2867 = cnd_take_branch_i & n2866;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1342:11 */
  assign n2873 = n2867 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1342:11 */
  assign n2876 = n2867 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1333:9 */
  assign n2878 = n2859 ? 1'b0 : n2873;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1333:9 */
  assign n2880 = n2859 ? n2864 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1333:9 */
  assign n2882 = n2859 ? 1'b0 : n2876;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1329:7 */
  assign n2884 = opc_mnemonic_s == 7'b0111110;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1351:24 */
  assign n2885 = opc_opcode_q[6]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1351:28 */
  assign n2886 = ~n2885;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1351:9 */
  assign n2889 = n2886 ? 4'b0110 : 4'b0111;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1357:12 */
  assign n2890 = ~clk_second_cycle_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1359:27 */
  assign n2892 = clk_mstate_i == 3'b010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1361:48 */
  assign n2893 = opc_opcode_q[4]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1359:11 */
  assign n2896 = n2892 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:133:5 */
  assign n2897 = opc_opcode_q[5]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1357:9 */
  assign n2898 = n2916 ? n2893 : n2897;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1367:27 */
  assign n2900 = clk_mstate_i == 3'b000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1367:37 */
  assign n2901 = cnd_take_branch_i & n2900;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1367:11 */
  assign n2907 = n2901 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1367:11 */
  assign n2910 = n2901 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1357:9 */
  assign n2912 = n2890 ? 1'b0 : n2907;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1357:9 */
  assign n2914 = n2890 ? n2896 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1357:9 */
  assign n2916 = n2892 & n2890;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1357:9 */
  assign n2918 = n2890 ? 1'b0 : n2910;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1349:7 */
  assign n2920 = opc_mnemonic_s == 7'b0011100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1378:12 */
  assign n2921 = ~clk_second_cycle_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1380:27 */
  assign n2923 = clk_mstate_i == 3'b010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1380:11 */
  assign n2926 = n2923 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1380:11 */
  assign n2929 = n2923 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1388:27 */
  assign n2931 = clk_mstate_i == 3'b000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1388:37 */
  assign n2932 = cnd_take_branch_i & n2931;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1388:11 */
  assign n2938 = n2932 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1388:11 */
  assign n2941 = n2932 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1378:9 */
  assign n2943 = n2921 ? 1'b0 : n2938;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1378:9 */
  assign n2945 = n2921 ? n2926 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1378:9 */
  assign n2947 = n2921 ? 1'b0 : n2941;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1378:9 */
  assign n2949 = n2921 ? n2929 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1374:7 */
  assign n2951 = opc_mnemonic_s == 7'b0011101;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1399:12 */
  assign n2952 = ~clk_second_cycle_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1401:27 */
  assign n2954 = clk_mstate_i == 3'b010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1404:48 */
  assign n2955 = opc_opcode_q[6]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1401:11 */
  assign n2958 = n2954 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1401:11 */
  assign n2961 = n2954 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:133:5 */
  assign n2962 = opc_opcode_q[5]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1399:9 */
  assign n2963 = n2983 ? n2955 : n2962;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1410:27 */
  assign n2965 = clk_mstate_i == 3'b000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1410:37 */
  assign n2966 = cnd_take_branch_i & n2965;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1410:11 */
  assign n2972 = n2966 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1410:11 */
  assign n2975 = n2966 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1399:9 */
  assign n2977 = n2952 ? n2958 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1399:9 */
  assign n2979 = n2952 ? 1'b0 : n2972;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1399:9 */
  assign n2981 = n2952 ? n2961 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1399:9 */
  assign n2983 = n2954 & n2952;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1399:9 */
  assign n2985 = n2952 ? 1'b0 : n2975;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1395:7 */
  assign n2987 = opc_mnemonic_s == 7'b0011110;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1422:48 */
  assign n2989 = clk_mstate_i == 3'b000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1422:31 */
  assign n2990 = n2989 & clk_second_cycle_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1422:9 */
  assign n2993 = n2990 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1417:7 */
  assign n2995 = opc_mnemonic_s == 7'b0011111;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1432:28 */
  assign n2996 = opc_opcode_q[3]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1432:32 */
  assign n2997 = ~n2996;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1431:44 */
  assign n2999 = 1'b0 | n2997;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1431:13 */
  assign n3006 = n2999 ? 1'b1 : n1823;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1431:13 */
  assign n3009 = n2999 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1431:13 */
  assign n3012 = n2999 ? 2'b00 : 2'b01;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1430:11 */
  assign n3014 = clk_mstate_i == 3'b010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1437:11 */
  assign n3019 = clk_mstate_i == 3'b011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1428:9 */
  assign n3020 = {n3019, n3014};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1428:9 */
  always @*
    case (n3020)
      2'b10: n3023 = 1'b1;
      2'b01: n3023 = 1'b0;
      default: n3023 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1428:9 */
  always @*
    case (n3020)
      2'b10: n3026 = 1'b1;
      2'b01: n3026 = 1'b0;
      default: n3026 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1428:9 */
  always @*
    case (n3020)
      2'b10: n3027 = n1823;
      2'b01: n3027 = n3006;
      default: n3027 = n1823;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1428:9 */
  always @*
    case (n3020)
      2'b10: n3030 = 1'b1;
      2'b01: n3030 = n3009;
      default: n3030 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1428:9 */
  always @*
    case (n3020)
      2'b10: n3032 = 2'b01;
      2'b01: n3032 = n3012;
      default: n3032 = 2'b01;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1427:7 */
  assign n3034 = opc_mnemonic_s == 7'b0100001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1448:25 */
  assign n3036 = clk_mstate_i == 3'b010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1448:9 */
  assign n3039 = n3036 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1448:9 */
  assign n3042 = n3036 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1448:9 */
  assign n3045 = n3036 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1447:7 */
  assign n3047 = opc_mnemonic_s == 7'b0100000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1456:25 */
  assign n3049 = clk_mstate_i == 3'b010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1456:9 */
  assign n3052 = n3049 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1456:9 */
  assign n3055 = n3049 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1456:9 */
  assign n3058 = n3049 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1455:7 */
  assign n3060 = opc_mnemonic_s == 7'b0100010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1468:28 */
  assign n3061 = opc_opcode_q[3]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1468:32 */
  assign n3062 = ~n3061;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1467:44 */
  assign n3064 = 1'b0 | n3062;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1467:13 */
  assign n3071 = n3064 ? 1'b1 : n1823;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1467:13 */
  assign n3074 = n3064 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1467:13 */
  assign n3077 = n3064 ? 2'b00 : 2'b01;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1466:11 */
  assign n3079 = clk_mstate_i == 3'b010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1473:11 */
  assign n3081 = clk_mstate_i == 3'b100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1464:9 */
  assign n3082 = {n3081, n3079};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1464:9 */
  always @*
    case (n3082)
      2'b10: n3085 = 1'b1;
      2'b01: n3085 = 1'b0;
      default: n3085 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1464:9 */
  always @*
    case (n3082)
      2'b10: n3086 = n1823;
      2'b01: n3086 = n3071;
      default: n3086 = n1823;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1464:9 */
  always @*
    case (n3082)
      2'b10: n3088 = 1'b0;
      2'b01: n3088 = n3074;
      default: n3088 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1464:9 */
  always @*
    case (n3082)
      2'b10: n3090 = 2'b01;
      2'b01: n3090 = n3077;
      default: n3090 = 2'b01;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1464:9 */
  always @*
    case (n3082)
      2'b10: n3093 = 1'b1;
      2'b01: n3093 = 1'b0;
      default: n3093 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1463:7 */
  assign n3095 = opc_mnemonic_s == 7'b0100011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1487:12 */
  assign n3096 = ~clk_second_cycle_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1487:52 */
  assign n3098 = clk_mstate_i == 3'b010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1487:35 */
  assign n3099 = n3098 & n3096;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1489:26 */
  assign n3100 = opc_opcode_q[3]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1489:30 */
  assign n3101 = ~n3100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1488:42 */
  assign n3103 = 1'b0 | n3101;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1487:9 */
  assign n3110 = n3117 ? 1'b1 : n1823;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1488:11 */
  assign n3113 = n3103 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1488:11 */
  assign n3116 = n3103 ? 2'b00 : 2'b01;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1487:9 */
  assign n3117 = n3103 & n3099;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1487:9 */
  assign n3119 = n3099 ? n3113 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1487:9 */
  assign n3121 = n3099 ? n3116 : 2'b01;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1496:48 */
  assign n3123 = clk_mstate_i == 3'b000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1496:31 */
  assign n3124 = n3123 & clk_second_cycle_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1496:9 */
  assign n3127 = n3124 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1483:7 */
  assign n3129 = opc_mnemonic_s == 7'b0100100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1503:25 */
  assign n3131 = clk_mstate_i == 3'b011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1503:9 */
  assign n3134 = n3131 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1503:9 */
  assign n3137 = n3131 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1501:7 */
  assign n3139 = opc_mnemonic_s == 7'b1000000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1511:25 */
  assign n3141 = clk_mstate_i == 3'b010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1512:26 */
  assign n3142 = opc_opcode_q[5]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1512:11 */
  assign n3145 = n3142 ? 1'b0 : 1'b1;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1512:11 */
  assign n3148 = n3142 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1512:11 */
  assign n3151 = n3142 ? 1'b0 : 1'b1;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1512:11 */
  assign n3154 = n3142 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1511:9 */
  assign n3156 = n3141 ? n3145 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1511:9 */
  assign n3158 = n3141 ? n3148 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1511:9 */
  assign n3160 = n3141 ? n3151 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1511:9 */
  assign n3162 = n3141 ? n3154 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1510:7 */
  assign n3164 = opc_mnemonic_s == 7'b0100101;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1525:12 */
  assign n3165 = ~clk_second_cycle_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1531:53 */
  assign n3167 = opc_opcode_q[1:0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1533:32 */
  assign n3168 = opc_opcode_q[7:4]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1534:17 */
  assign n3171 = n3168 == 4'b1001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1536:17 */
  assign n3174 = n3168 == 4'b1000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1538:17 */
  assign n3177 = n3168 == 4'b0011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1533:15 */
  assign n3178 = {n3177, n3174, n3171};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:221:10 */
  assign n3179 = n1827[3:2]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1533:15 */
  always @*
    case (n3178)
      3'b100: n3180 = 2'b01;
      3'b010: n3180 = 2'b10;
      3'b001: n3180 = 2'b11;
      default: n3180 = n3179;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1528:13 */
  assign n3182 = clk_mstate_i == 3'b010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1549:13 */
  assign n3184 = clk_mstate_i == 3'b011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1555:13 */
  assign n3186 = clk_mstate_i == 3'b100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1526:11 */
  assign n3187 = {n3186, n3184, n3182};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1526:11 */
  always @*
    case (n3187)
      3'b100: n3190 = 1'b0;
      3'b010: n3190 = 1'b1;
      3'b001: n3190 = 1'b0;
      default: n3190 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1526:11 */
  always @*
    case (n3187)
      3'b100: n3194 = 1'b0;
      3'b010: n3194 = 1'b1;
      3'b001: n3194 = 1'b1;
      default: n3194 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:221:10 */
  assign n3195 = n1827[1:0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1526:11 */
  always @*
    case (n3187)
      3'b100: n3196 = n3195;
      3'b010: n3196 = n3195;
      3'b001: n3196 = n3167;
      default: n3196 = n3195;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:221:10 */
  assign n3197 = n1827[3:2]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1526:11 */
  always @*
    case (n3187)
      3'b100: n3198 = n3197;
      3'b010: n3198 = n3197;
      3'b001: n3198 = n3180;
      default: n3198 = n3197;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:221:10 */
  assign n3199 = n1827[7:4]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1526:11 */
  always @*
    case (n3187)
      3'b100: n3200 = n3199;
      3'b010: n3200 = n3199;
      3'b001: n3200 = 4'b0000;
      default: n3200 = n3199;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1526:11 */
  always @*
    case (n3187)
      3'b100: n3202 = n1831;
      3'b010: n3202 = n1831;
      3'b001: n3202 = 1'b1;
      default: n3202 = n1831;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1526:11 */
  always @*
    case (n3187)
      3'b100: n3206 = 1'b1;
      3'b010: n3206 = 1'b1;
      3'b001: n3206 = 1'b0;
      default: n3206 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1565:27 */
  assign n3208 = clk_mstate_i == 3'b000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1565:53 */
  assign n3210 = clk_mstate_i == 3'b001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1565:37 */
  assign n3211 = n3208 | n3210;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1565:11 */
  assign n3214 = n3211 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1525:9 */
  assign n3216 = n3165 ? n3190 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1525:9 */
  assign n3218 = n3165 ? n3194 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1525:9 */
  assign n3219 = {n3200, n3198, n3196};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1525:9 */
  assign n3220 = n3165 ? n3219 : n1827;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1525:9 */
  assign n3221 = n3165 ? n3202 : n1831;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1525:9 */
  assign n3222 = n3165 ? n3206 : n3214;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1522:7 */
  assign n3224 = opc_mnemonic_s == 7'b0101101;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1575:12 */
  assign n3225 = ~clk_second_cycle_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1581:53 */
  assign n3226 = opc_opcode_q[1:0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1580:48 */
  assign n3228 = {6'b000000, n3226};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1578:13 */
  assign n3230 = clk_mstate_i == 3'b010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1587:13 */
  assign n3233 = clk_mstate_i == 3'b011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1594:13 */
  assign n3235 = clk_mstate_i == 3'b100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1576:11 */
  assign n3236 = {n3235, n3233, n3230};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1576:11 */
  always @*
    case (n3236)
      3'b100: n3240 = 1'b0;
      3'b010: n3240 = 1'b1;
      3'b001: n3240 = 1'b1;
      default: n3240 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1580:48 */
  assign n3241 = n3228[3:0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:221:10 */
  assign n3242 = n1827[3:0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1576:11 */
  always @*
    case (n3236)
      3'b100: n3243 = n3242;
      3'b010: n3243 = 4'b1111;
      3'b001: n3243 = n3241;
      default: n3243 = n3242;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1580:48 */
  assign n3244 = n3228[7:4]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:221:10 */
  assign n3245 = n1827[7:4]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1576:11 */
  always @*
    case (n3236)
      3'b100: n3246 = n3245;
      3'b010: n3246 = n3245;
      3'b001: n3246 = n3244;
      default: n3246 = n3245;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1576:11 */
  always @*
    case (n3236)
      3'b100: n3249 = n1831;
      3'b010: n3249 = 1'b1;
      3'b001: n3249 = 1'b1;
      default: n3249 = n1831;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1576:11 */
  always @*
    case (n3236)
      3'b100: n3253 = 1'b1;
      3'b010: n3253 = 1'b1;
      3'b001: n3253 = 1'b0;
      default: n3253 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1605:13 */
  assign n3255 = clk_mstate_i == 3'b000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1610:13 */
  assign n3257 = clk_mstate_i == 3'b001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1603:11 */
  assign n3258 = {n3257, n3255};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1603:11 */
  always @*
    case (n3258)
      2'b10: n3261 = 1'b1;
      2'b01: n3261 = 1'b0;
      default: n3261 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1603:11 */
  always @*
    case (n3258)
      2'b10: n3264 = 1'b1;
      2'b01: n3264 = 1'b0;
      default: n3264 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1603:11 */
  always @*
    case (n3258)
      2'b10: n3267 = 1'b1;
      2'b01: n3267 = 1'b0;
      default: n3267 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1603:11 */
  always @*
    case (n3258)
      2'b10: n3271 = 1'b1;
      2'b01: n3271 = 1'b1;
      default: n3271 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1575:9 */
  assign n3273 = n3225 ? 1'b0 : n3261;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1575:9 */
  assign n3275 = n3225 ? n3240 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1575:9 */
  assign n3277 = n3225 ? 1'b0 : n3264;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1575:9 */
  assign n3279 = n3225 ? 1'b0 : n3267;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1575:9 */
  assign n3280 = {n3246, n3243};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1575:9 */
  assign n3281 = n3225 ? n3280 : n1827;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1575:9 */
  assign n3282 = n3225 ? n3249 : n1831;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1575:9 */
  assign n3283 = n3225 ? n3253 : n3271;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1572:7 */
  assign n3285 = opc_mnemonic_s == 7'b0100110;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1627:12 */
  assign n3286 = ~clk_second_cycle_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1630:27 */
  assign n3288 = clk_mstate_i == 3'b010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1632:28 */
  assign n3289 = opc_opcode_q[6]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1632:32 */
  assign n3290 = ~n3289;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1632:13 */
  assign n3293 = n3290 ? 2'b01 : 2'b10;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1630:11 */
  assign n3296 = n3288 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1630:11 */
  assign n3298 = n3288 ? n3293 : 2'b00;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1640:27 */
  assign n3300 = clk_mstate_i == 3'b000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1640:11 */
  assign n3303 = n3300 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1640:11 */
  assign n3306 = n3300 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1627:9 */
  assign n3308 = n3286 ? 1'b0 : n3303;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1627:9 */
  assign n3310 = n3286 ? n3296 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1627:9 */
  assign n3312 = n3286 ? n3298 : 2'b00;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1627:9 */
  assign n3314 = n3286 ? 1'b0 : n3306;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1624:7 */
  assign n3316 = opc_mnemonic_s == 7'b0100111;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1654:24 */
  assign n3317 = opc_opcode_q[4]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1654:28 */
  assign n3318 = ~n3317;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1654:9 */
  assign n3321 = n3318 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1654:9 */
  assign n3324 = n3318 ? 1'b0 : 1'b1;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1660:12 */
  assign n3325 = ~clk_second_cycle_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1664:13 */
  assign n3327 = clk_mstate_i == 3'b010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1670:30 */
  assign n3328 = opc_opcode_q[4]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1670:15 */
  assign n3331 = n3328 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1670:15 */
  assign n3334 = n3328 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1669:13 */
  assign n3336 = clk_mstate_i == 3'b100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1662:11 */
  assign n3337 = {n3336, n3327};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1662:11 */
  always @*
    case (n3337)
      2'b10: n3339 = n3331;
      2'b01: n3339 = 1'b0;
      default: n3339 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1662:11 */
  always @*
    case (n3337)
      2'b10: n3342 = n3334;
      2'b01: n3342 = 1'b1;
      default: n3342 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1662:11 */
  always @*
    case (n3337)
      2'b10: n3345 = 1'b0;
      2'b01: n3345 = 1'b1;
      default: n3345 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1680:27 */
  assign n3347 = clk_mstate_i == 3'b001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1681:28 */
  assign n3348 = opc_opcode_q[4]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1681:32 */
  assign n3349 = ~n3348;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1681:13 */
  assign n3352 = n3349 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1681:13 */
  assign n3355 = n3349 ? 1'b0 : 1'b1;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1681:13 */
  assign n3358 = n3349 ? 1'b0 : 1'b1;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1681:13 */
  assign n3361 = n3349 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1680:11 */
  assign n3363 = n3347 ? n3352 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1680:11 */
  assign n3365 = n3347 ? n3355 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1680:11 */
  assign n3367 = n3347 ? n3358 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1680:11 */
  assign n3369 = n3347 ? n3361 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1660:9 */
  assign n3371 = n3325 ? 1'b0 : n3363;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1660:9 */
  assign n3372 = n3325 ? n3339 : n3365;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1660:9 */
  assign n3373 = n3325 ? n3342 : n3367;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1660:9 */
  assign n3375 = n3325 ? n3345 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1660:9 */
  assign n3377 = n3325 ? 1'b0 : n3369;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1660:9 */
  assign n3380 = n3325 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1651:7 */
  assign n3382 = opc_mnemonic_s == 7'b0101000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1696:7 */
  assign n3384 = opc_mnemonic_s == 7'b0101001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1705:28 */
  assign n3385 = opc_opcode_q[3]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1705:32 */
  assign n3386 = ~n3385;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1704:44 */
  assign n3388 = 1'b0 | n3386;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1704:13 */
  assign n3395 = n3388 ? 1'b1 : n1823;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1704:13 */
  assign n3398 = n3388 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1704:13 */
  assign n3401 = n3388 ? 2'b00 : 2'b01;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1703:11 */
  assign n3403 = clk_mstate_i == 3'b010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1710:11 */
  assign n3408 = clk_mstate_i == 3'b011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1714:11 */
  assign n3413 = clk_mstate_i == 3'b100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1701:9 */
  assign n3414 = {n3413, n3408, n3403};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1701:9 */
  always @*
    case (n3414)
      3'b100: n3417 = 1'b1;
      3'b010: n3417 = 1'b0;
      3'b001: n3417 = 1'b0;
      default: n3417 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1701:9 */
  always @*
    case (n3414)
      3'b100: n3420 = 1'b0;
      3'b010: n3420 = 1'b1;
      3'b001: n3420 = 1'b0;
      default: n3420 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1701:9 */
  always @*
    case (n3414)
      3'b100: n3423 = 1'b1;
      3'b010: n3423 = 1'b0;
      3'b001: n3423 = 1'b0;
      default: n3423 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1701:9 */
  always @*
    case (n3414)
      3'b100: n3424 = n1823;
      3'b010: n3424 = n1823;
      3'b001: n3424 = n3395;
      default: n3424 = n1823;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1701:9 */
  always @*
    case (n3414)
      3'b100: n3427 = 1'b0;
      3'b010: n3427 = 1'b1;
      3'b001: n3427 = n3398;
      default: n3427 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1701:9 */
  always @*
    case (n3414)
      3'b100: n3430 = 4'b0001;
      3'b010: n3430 = 4'b1100;
      3'b001: n3430 = 4'b1100;
      default: n3430 = 4'b1100;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1701:9 */
  always @*
    case (n3414)
      3'b100: n3432 = 2'b01;
      3'b010: n3432 = 2'b01;
      3'b001: n3432 = n3401;
      default: n3432 = 2'b01;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1700:7 */
  assign n3434 = opc_mnemonic_s == 7'b0101010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1729:13 */
  assign n3436 = clk_mstate_i == 3'b000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1733:13 */
  assign n3441 = clk_mstate_i == 3'b010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1727:11 */
  assign n3442 = {n3441, n3436};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1727:11 */
  always @*
    case (n3442)
      2'b10: n3445 = 1'b1;
      2'b01: n3445 = 1'b0;
      default: n3445 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1727:11 */
  always @*
    case (n3442)
      2'b10: n3448 = 1'b0;
      2'b01: n3448 = 1'b1;
      default: n3448 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1727:11 */
  always @*
    case (n3442)
      2'b10: n3451 = 1'b1;
      2'b01: n3451 = 1'b0;
      default: n3451 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1727:11 */
  always @*
    case (n3442)
      2'b10: n3454 = 4'b0001;
      2'b01: n3454 = 4'b1100;
      default: n3454 = 4'b1100;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1726:9 */
  assign n3456 = clk_second_cycle_i ? n3445 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1726:9 */
  assign n3458 = clk_second_cycle_i ? n3448 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1726:9 */
  assign n3460 = clk_second_cycle_i ? n3451 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1726:9 */
  assign n3462 = clk_second_cycle_i ? n3454 : 4'b1100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1723:7 */
  assign n3464 = opc_mnemonic_s == 7'b0101011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1747:12 */
  assign n3465 = ~clk_second_cycle_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1749:27 */
  assign n3467 = clk_mstate_i == 3'b100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1750:28 */
  assign n3468 = opc_opcode_q[1:0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1750:41 */
  assign n3470 = n3468 == 2'b00;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1752:31 */
  assign n3471 = opc_opcode_q[1]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1752:35 */
  assign n3472 = ~n3471;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1752:13 */
  assign n3475 = n3472 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1752:13 */
  assign n3478 = n3472 ? 1'b0 : 1'b1;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1752:13 */
  assign n3481 = n3472 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1752:13 */
  assign n3484 = n3472 ? 1'b0 : 1'b1;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1750:13 */
  assign n3486 = n3470 ? 1'b0 : n3475;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1750:13 */
  assign n3488 = n3470 ? 1'b0 : n3478;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1750:13 */
  assign n3490 = n3470 ? 1'b0 : n3481;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1750:13 */
  assign n3492 = n3470 ? 1'b0 : n3484;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1750:13 */
  assign n3495 = n3470 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1749:11 */
  assign n3498 = n3467 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1749:11 */
  assign n3500 = n3467 ? n3486 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1749:11 */
  assign n3502 = n3467 ? n3488 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1749:11 */
  assign n3504 = n3467 ? n3490 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1749:11 */
  assign n3506 = n3467 ? n3492 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1749:11 */
  assign n3508 = n3467 ? n3495 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1767:13 */
  assign n3510 = clk_mstate_i == 3'b000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1772:13 */
  assign n3512 = clk_mstate_i == 3'b001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1781:30 */
  assign n3513 = opc_opcode_q[1:0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1781:43 */
  assign n3515 = n3513 == 2'b00;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1783:33 */
  assign n3516 = opc_opcode_q[1]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1783:37 */
  assign n3517 = ~n3516;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1783:15 */
  assign n3520 = n3517 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1783:15 */
  assign n3523 = n3517 ? 1'b0 : 1'b1;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1781:15 */
  assign n3526 = n3515 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1781:15 */
  assign n3528 = n3515 ? 1'b0 : n3520;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1781:15 */
  assign n3530 = n3515 ? 1'b0 : n3523;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1777:13 */
  assign n3532 = clk_mstate_i == 3'b010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1764:11 */
  assign n3533 = {n3532, n3512, n3510};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1764:11 */
  always @*
    case (n3533)
      3'b100: n3537 = 1'b0;
      3'b010: n3537 = 1'b1;
      3'b001: n3537 = 1'b1;
      default: n3537 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1764:11 */
  always @*
    case (n3533)
      3'b100: n3541 = 1'b1;
      3'b010: n3541 = 1'b1;
      3'b001: n3541 = 1'b0;
      default: n3541 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1764:11 */
  always @*
    case (n3533)
      3'b100: n3543 = n3526;
      3'b010: n3543 = 1'b0;
      3'b001: n3543 = 1'b0;
      default: n3543 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1764:11 */
  always @*
    case (n3533)
      3'b100: n3545 = n3528;
      3'b010: n3545 = 1'b0;
      3'b001: n3545 = 1'b0;
      default: n3545 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1764:11 */
  always @*
    case (n3533)
      3'b100: n3547 = n3530;
      3'b010: n3547 = 1'b0;
      3'b001: n3547 = 1'b0;
      default: n3547 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1764:11 */
  always @*
    case (n3533)
      3'b100: n3550 = 4'b0001;
      3'b010: n3550 = 4'b1100;
      3'b001: n3550 = 4'b1100;
      default: n3550 = 4'b1100;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1747:9 */
  assign n3552 = n3465 ? 1'b0 : n3537;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1747:9 */
  assign n3554 = n3465 ? n3498 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1747:9 */
  assign n3556 = n3465 ? 1'b0 : n3541;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1747:9 */
  assign n3558 = n3465 ? 1'b0 : n3543;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1747:9 */
  assign n3560 = n3465 ? 1'b0 : n3545;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1747:9 */
  assign n3562 = n3465 ? n3500 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1747:9 */
  assign n3564 = n3465 ? 1'b0 : n3547;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1747:9 */
  assign n3566 = n3465 ? n3502 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1747:9 */
  assign n3568 = n3465 ? 4'b1100 : n3550;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1747:9 */
  assign n3570 = n3465 ? n3504 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1747:9 */
  assign n3572 = n3465 ? n3506 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1747:9 */
  assign n3574 = n3465 ? n3508 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1744:7 */
  assign n3576 = opc_mnemonic_s == 7'b0101100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1799:25 */
  assign n3578 = clk_mstate_i == 3'b011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1799:9 */
  assign n3581 = n3578 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1799:9 */
  assign n3584 = n3578 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1797:7 */
  assign n3586 = opc_mnemonic_s == 7'b0111100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1807:24 */
  assign n3587 = opc_opcode_q[4]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1807:28 */
  assign n3588 = ~n3587;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1807:9 */
  assign n3591 = n3588 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1812:12 */
  assign n3592 = ~clk_second_cycle_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1812:52 */
  assign n3594 = clk_mstate_i == 3'b011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1812:35 */
  assign n3595 = n3594 & n3592;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1815:26 */
  assign n3596 = opc_opcode_q[4]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1816:28 */
  assign n3597 = opc_opcode_q[1]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1816:32 */
  assign n3598 = ~n3597;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1816:13 */
  assign n3601 = n3598 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1816:13 */
  assign n3604 = n3598 ? 1'b0 : 1'b1;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1815:11 */
  assign n3607 = n3596 ? 1'b0 : 1'b1;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1815:11 */
  assign n3609 = n3596 ? n3601 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1815:11 */
  assign n3611 = n3596 ? n3604 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1812:9 */
  assign n3614 = n3595 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1812:9 */
  assign n3616 = n3595 ? n3607 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1812:9 */
  assign n3618 = n3595 ? n3609 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1812:9 */
  assign n3620 = n3595 ? n3611 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1806:7 */
  assign n3622 = opc_mnemonic_s == 7'b0101110;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1832:12 */
  assign n3623 = ~clk_second_cycle_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1832:52 */
  assign n3625 = clk_mstate_i == 3'b011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1832:35 */
  assign n3626 = n3625 & n3623;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1832:9 */
  assign n3629 = n3626 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1832:9 */
  assign n3632 = n3626 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1830:7 */
  assign n3634 = opc_mnemonic_s == 7'b1000010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1839:48 */
  assign n3636 = clk_mstate_i == 3'b010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1839:31 */
  assign n3637 = n3636 & clk_second_cycle_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1839:9 */
  assign n3640 = n3637 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1839:9 */
  assign n3643 = n3637 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1838:7 */
  assign n3645 = opc_mnemonic_s == 7'b1000011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1846:12 */
  assign n3646 = ~clk_second_cycle_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1849:13 */
  assign n3648 = clk_mstate_i == 3'b010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1853:13 */
  assign n3650 = clk_mstate_i == 3'b011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1860:13 */
  assign n3652 = clk_mstate_i == 3'b100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1847:11 */
  assign n3653 = {n3652, n3650, n3648};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1847:11 */
  always @*
    case (n3653)
      3'b100: n3656 = 1'b1;
      3'b010: n3656 = 1'b1;
      3'b001: n3656 = n1823;
      default: n3656 = n1823;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1847:11 */
  always @*
    case (n3653)
      3'b100: n3659 = 1'b1;
      3'b010: n3659 = 1'b0;
      3'b001: n3659 = 1'b0;
      default: n3659 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1847:11 */
  always @*
    case (n3653)
      3'b100: n3662 = 1'b1;
      3'b010: n3662 = 1'b0;
      3'b001: n3662 = 1'b0;
      default: n3662 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1847:11 */
  always @*
    case (n3653)
      3'b100: n3665 = 1'b0;
      3'b010: n3665 = 1'b1;
      3'b001: n3665 = 1'b0;
      default: n3665 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1847:11 */
  always @*
    case (n3653)
      3'b100: n3669 = 2'b11;
      3'b010: n3669 = 2'b10;
      3'b001: n3669 = 2'b01;
      default: n3669 = 2'b01;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1847:11 */
  always @*
    case (n3653)
      3'b100: n3672 = 1'b0;
      3'b010: n3672 = 1'b0;
      3'b001: n3672 = 1'b1;
      default: n3672 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1877:33 */
  assign n3674 = opc_mnemonic_s == 7'b0110000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1880:36 */
  assign n3676 = opc_mnemonic_s == 7'b1000100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1880:15 */
  assign n3679 = n3676 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1877:15 */
  assign n3682 = n3674 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1877:15 */
  assign n3684 = n3674 ? 1'b1 : n3679;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1874:13 */
  assign n3686 = clk_mstate_i == 3'b000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1885:13 */
  assign n3688 = clk_mstate_i == 3'b001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1891:13 */
  assign n3690 = clk_mstate_i == 3'b010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1872:11 */
  assign n3691 = {n3690, n3688, n3686};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1872:11 */
  always @*
    case (n3691)
      3'b100: n3694 = 1'b0;
      3'b010: n3694 = 1'b0;
      3'b001: n3694 = 1'b1;
      default: n3694 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1872:11 */
  always @*
    case (n3691)
      3'b100: n3697 = 1'b0;
      3'b010: n3697 = 1'b0;
      3'b001: n3697 = 1'b1;
      default: n3697 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1872:11 */
  always @*
    case (n3691)
      3'b100: n3699 = 1'b0;
      3'b010: n3699 = 1'b0;
      3'b001: n3699 = n3682;
      default: n3699 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1872:11 */
  always @*
    case (n3691)
      3'b100: n3702 = 1'b1;
      3'b010: n3702 = 1'b0;
      3'b001: n3702 = 1'b0;
      default: n3702 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1872:11 */
  always @*
    case (n3691)
      3'b100: n3704 = 1'b0;
      3'b010: n3704 = 1'b0;
      3'b001: n3704 = n3684;
      default: n3704 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1846:9 */
  assign n3705 = n3646 ? n3656 : n1823;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1846:9 */
  assign n3706 = n3646 ? n3659 : n3694;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1846:9 */
  assign n3708 = n3646 ? n3662 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1846:9 */
  assign n3710 = n3646 ? 1'b0 : n3697;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1846:9 */
  assign n3712 = n3646 ? n3665 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1846:9 */
  assign n3714 = n3646 ? 1'b0 : n3699;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1846:9 */
  assign n3716 = n3646 ? n3669 : 2'b01;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1846:9 */
  assign n3718 = n3646 ? n3672 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1846:9 */
  assign n3720 = n3646 ? 1'b0 : n3702;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1846:9 */
  assign n3722 = n3646 ? 1'b0 : n3704;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1845:7 */
  assign n3724 = opc_mnemonic_s == 7'b0101111;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1845:19 */
  assign n3726 = opc_mnemonic_s == 7'b0110000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1845:19 */
  assign n3727 = n3724 | n3726;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1845:29 */
  assign n3729 = opc_mnemonic_s == 7'b1000100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1845:29 */
  assign n3730 = n3727 | n3729;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1903:25 */
  assign n3732 = clk_mstate_i == 3'b010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1908:26 */
  assign n3733 = opc_opcode_q[4]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1908:11 */
  assign n3736 = n3733 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1908:11 */
  assign n3738 = n3733 ? alu_carry_i : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1908:11 */
  assign n3741 = n3733 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1903:9 */
  assign n3744 = n3732 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1903:9 */
  assign n3747 = n3732 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1903:9 */
  assign n3750 = n3732 ? 4'b0101 : 4'b1100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1903:9 */
  assign n3752 = n3732 ? n3736 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1903:9 */
  assign n3754 = n3732 ? n3738 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1903:9 */
  assign n3756 = n3732 ? n3741 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1902:7 */
  assign n3758 = opc_mnemonic_s == 7'b0110001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1917:25 */
  assign n3760 = clk_mstate_i == 3'b010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1922:26 */
  assign n3761 = opc_opcode_q[4]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1922:30 */
  assign n3762 = ~n3761;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1922:11 */
  assign n3765 = n3762 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1922:11 */
  assign n3767 = n3762 ? alu_carry_i : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1922:11 */
  assign n3770 = n3762 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1917:9 */
  assign n3773 = n3760 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1917:9 */
  assign n3776 = n3760 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1917:9 */
  assign n3779 = n3760 ? 4'b0110 : 4'b1100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1917:9 */
  assign n3781 = n3760 ? n3765 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1917:9 */
  assign n3783 = n3760 ? n3767 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1917:9 */
  assign n3785 = n3760 ? n3770 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1916:7 */
  assign n3787 = opc_mnemonic_s == 7'b0110010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1931:25 */
  assign n3789 = clk_mstate_i == 3'b010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1932:26 */
  assign n3790 = opc_opcode_q[4]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1932:11 */
  assign n3793 = n3790 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1932:11 */
  assign n3796 = n3790 ? 1'b0 : 1'b1;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1931:9 */
  assign n3798 = n3789 ? n3793 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1931:9 */
  assign n3800 = n3789 ? n3796 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1930:7 */
  assign n3802 = opc_mnemonic_s == 7'b1000101;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1941:25 */
  assign n3804 = clk_mstate_i == 3'b010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1942:26 */
  assign n3805 = opc_opcode_q[4]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1942:11 */
  assign n3808 = n3805 ? 1'b0 : 1'b1;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1942:11 */
  assign n3811 = n3805 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1941:9 */
  assign n3813 = n3804 ? n3808 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1941:9 */
  assign n3815 = n3804 ? n3811 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1940:7 */
  assign n3817 = opc_mnemonic_s == 7'b0110011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1951:25 */
  assign n3819 = clk_mstate_i == 3'b010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1952:45 */
  assign n3820 = opc_opcode_q[4]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1951:9 */
  assign n3822 = n3819 ? n3820 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1951:9 */
  assign n3825 = n3819 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1950:7 */
  assign n3827 = opc_mnemonic_s == 7'b0110100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1958:25 */
  assign n3829 = clk_mstate_i == 3'b010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1958:9 */
  assign n3832 = n3829 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1957:7 */
  assign n3834 = opc_mnemonic_s == 7'b0110101;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1964:25 */
  assign n3836 = clk_mstate_i == 3'b010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1965:26 */
  assign n3837 = opc_opcode_q[4]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1965:11 */
  assign n3840 = n3837 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1965:11 */
  assign n3843 = n3837 ? 1'b0 : 1'b1;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1964:9 */
  assign n3845 = n3836 ? n3840 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1964:9 */
  assign n3847 = n3836 ? n3843 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1963:7 */
  assign n3849 = opc_mnemonic_s == 7'b0110110;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1976:25 */
  assign n3851 = clk_mstate_i == 3'b010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1976:9 */
  assign n3854 = n3851 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1976:9 */
  assign n3857 = n3851 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1973:7 */
  assign n3859 = opc_mnemonic_s == 7'b0110111;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1987:28 */
  assign n3860 = opc_opcode_q[3]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1987:32 */
  assign n3861 = ~n3860;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1986:44 */
  assign n3863 = 1'b0 | n3861;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1986:13 */
  assign n3870 = n3863 ? 1'b1 : n1823;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1986:13 */
  assign n3873 = n3863 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1986:13 */
  assign n3876 = n3863 ? 2'b00 : 2'b01;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1985:11 */
  assign n3878 = clk_mstate_i == 3'b010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1997:28 */
  assign n3879 = opc_opcode_q[4]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1997:13 */
  assign n3882 = n3879 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1993:11 */
  assign n3884 = clk_mstate_i == 3'b011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:2007:28 */
  assign n3885 = opc_opcode_q[4]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:2007:13 */
  assign n3888 = n3885 ? 4'b1011 : 4'b1100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:2004:11 */
  assign n3890 = clk_mstate_i == 3'b100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1983:9 */
  assign n3891 = {n3890, n3884, n3878};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1983:9 */
  always @*
    case (n3891)
      3'b100: n3894 = 1'b0;
      3'b010: n3894 = 1'b1;
      3'b001: n3894 = 1'b0;
      default: n3894 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1983:9 */
  always @*
    case (n3891)
      3'b100: n3897 = 1'b0;
      3'b010: n3897 = 1'b1;
      3'b001: n3897 = 1'b0;
      default: n3897 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1983:9 */
  always @*
    case (n3891)
      3'b100: n3900 = 1'b1;
      3'b010: n3900 = 1'b0;
      3'b001: n3900 = 1'b0;
      default: n3900 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1983:9 */
  always @*
    case (n3891)
      3'b100: n3901 = n1823;
      3'b010: n3901 = n1823;
      3'b001: n3901 = n3870;
      default: n3901 = n1823;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1983:9 */
  always @*
    case (n3891)
      3'b100: n3904 = 1'b0;
      3'b010: n3904 = 1'b1;
      3'b001: n3904 = n3873;
      default: n3904 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1983:9 */
  always @*
    case (n3891)
      3'b100: n3906 = n3888;
      3'b010: n3906 = 4'b1100;
      3'b001: n3906 = 4'b1100;
      default: n3906 = 4'b1100;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1983:9 */
  always @*
    case (n3891)
      3'b100: n3908 = 1'b0;
      3'b010: n3908 = n3882;
      3'b001: n3908 = 1'b0;
      default: n3908 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1983:9 */
  always @*
    case (n3891)
      3'b100: n3910 = 2'b01;
      3'b010: n3910 = 2'b01;
      3'b001: n3910 = n3876;
      default: n3910 = 2'b01;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1983:9 */
  always @*
    case (n3891)
      3'b100: n3913 = 1'b1;
      3'b010: n3913 = 1'b0;
      3'b001: n3913 = 1'b0;
      default: n3913 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:1982:7 */
  assign n3915 = opc_mnemonic_s == 7'b0111000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:2024:28 */
  assign n3916 = opc_opcode_q[3]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:2024:32 */
  assign n3917 = ~n3916;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:2023:44 */
  assign n3919 = 1'b0 | n3917;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:2023:13 */
  assign n3926 = n3919 ? 1'b1 : n1823;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:2023:13 */
  assign n3929 = n3919 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:2023:13 */
  assign n3932 = n3919 ? 2'b00 : 2'b01;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:2022:11 */
  assign n3934 = clk_mstate_i == 3'b010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:2029:11 */
  assign n3939 = clk_mstate_i == 3'b011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:2033:11 */
  assign n3944 = clk_mstate_i == 3'b100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:2020:9 */
  assign n3945 = {n3944, n3939, n3934};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:2020:9 */
  always @*
    case (n3945)
      3'b100: n3948 = 1'b1;
      3'b010: n3948 = 1'b0;
      3'b001: n3948 = 1'b0;
      default: n3948 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:2020:9 */
  always @*
    case (n3945)
      3'b100: n3951 = 1'b0;
      3'b010: n3951 = 1'b1;
      3'b001: n3951 = 1'b0;
      default: n3951 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:2020:9 */
  always @*
    case (n3945)
      3'b100: n3954 = 1'b1;
      3'b010: n3954 = 1'b0;
      3'b001: n3954 = 1'b0;
      default: n3954 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:2020:9 */
  always @*
    case (n3945)
      3'b100: n3955 = n1823;
      3'b010: n3955 = n1823;
      3'b001: n3955 = n3926;
      default: n3955 = n1823;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:2020:9 */
  always @*
    case (n3945)
      3'b100: n3958 = 1'b0;
      3'b010: n3958 = 1'b1;
      3'b001: n3958 = n3929;
      default: n3958 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:2020:9 */
  always @*
    case (n3945)
      3'b100: n3961 = 4'b0010;
      3'b010: n3961 = 4'b1100;
      3'b001: n3961 = 4'b1100;
      default: n3961 = 4'b1100;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:2020:9 */
  always @*
    case (n3945)
      3'b100: n3963 = 2'b01;
      3'b010: n3963 = 2'b01;
      3'b001: n3963 = n3932;
      default: n3963 = 2'b01;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:2019:7 */
  assign n3965 = opc_mnemonic_s == 7'b0111001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:2048:13 */
  assign n3967 = clk_mstate_i == 3'b000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:2052:13 */
  assign n3972 = clk_mstate_i == 3'b010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:2046:11 */
  assign n3973 = {n3972, n3967};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:2046:11 */
  always @*
    case (n3973)
      2'b10: n3976 = 1'b1;
      2'b01: n3976 = 1'b0;
      default: n3976 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:2046:11 */
  always @*
    case (n3973)
      2'b10: n3979 = 1'b0;
      2'b01: n3979 = 1'b1;
      default: n3979 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:2046:11 */
  always @*
    case (n3973)
      2'b10: n3982 = 1'b1;
      2'b01: n3982 = 1'b0;
      default: n3982 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:2046:11 */
  always @*
    case (n3973)
      2'b10: n3985 = 4'b0010;
      2'b01: n3985 = 4'b1100;
      default: n3985 = 4'b1100;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:2045:9 */
  assign n3987 = clk_second_cycle_i ? n3976 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:2045:9 */
  assign n3989 = clk_second_cycle_i ? n3979 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:2045:9 */
  assign n3991 = clk_second_cycle_i ? n3982 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:2045:9 */
  assign n3993 = clk_second_cycle_i ? n3985 : 4'b1100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:2042:7 */
  assign n3995 = opc_mnemonic_s == 7'b0111010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  assign n3996 = {n3995, n3965, n3915, n3859, n3849, n3834, n3827, n3817, n3802, n3787, n3758, n3730, n3645, n3634, n3622, n3586, n3576, n3464, n3434, n3384, n3382, n3316, n3285, n3224, n3164, n3139, n3129, n3095, n3060, n3047, n3034, n2995, n2987, n2951, n2920, n2884, n2858, n2832, n2806, n2779, n2748, n2714, n2683, n2652, n2591, n2580, n2569, n2559, n2539, n2532, n2516, n2452, n2437, n2422, n2386, n2340, n2319, n2309, n2296, n2280, n2273, n2260, n2140, n2028, n1998, n1948, n1896};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n3998 = n3987;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n3998 = n3948;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n3998 = n3894;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n3998 = n3854;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n3998 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n3998 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n3998 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n3998 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n3998 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n3998 = n3773;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n3998 = n3744;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n3998 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n3998 = n3640;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n3998 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n3998 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n3998 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n3998 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n3998 = n3456;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n3998 = n3417;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n3998 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n3998 = n3371;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n3998 = n3308;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n3998 = n3273;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n3998 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n3998 = n3156;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n3998 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n3998 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n3998 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n3998 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n3998 = n3039;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n3998 = n3023;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n3998 = n2993;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n3998 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n3998 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n3998 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n3998 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n3998 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n3998 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n3998 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n3998 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n3998 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n3998 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n3998 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n3998 = n2635;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n3998 = n2586;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n3998 = n2575;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n3998 = n2564;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n3998 = n2553;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n3998 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n3998 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n3998 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n3998 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n3998 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n3998 = n2408;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n3998 = n2362;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n3998 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n3998 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n3998 = n2301;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n3998 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n3998 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n3998 = n2265;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n3998 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n3998 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n3998 = n2020;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n3998 = n1981;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n3998 = n1932;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n3998 = n1869;
      default: n3998 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4001 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4001 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4001 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4001 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4001 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4001 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4001 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4001 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4001 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4001 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4001 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4001 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4001 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4001 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4001 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4001 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4001 = n3552;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4001 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4001 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4001 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4001 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4001 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4001 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4001 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4001 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4001 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4001 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4001 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4001 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4001 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4001 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4001 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4001 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4001 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4001 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4001 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4001 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4001 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4001 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4001 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4001 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4001 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4001 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4001 = n2637;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4001 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4001 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4001 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4001 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4001 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4001 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4001 = n2496;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4001 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4001 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4001 = n2410;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4001 = n2364;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4001 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4001 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4001 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4001 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4001 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4001 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4001 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4001 = n2116;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4001 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4001 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4001 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4001 = 1'b0;
      default: n4001 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4004 = n3989;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4004 = n3951;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4004 = n3897;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4004 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4004 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4004 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4004 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4004 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4004 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4004 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4004 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4004 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4004 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4004 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4004 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4004 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4004 = n3554;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4004 = n3458;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4004 = n3420;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4004 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4004 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4004 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4004 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4004 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4004 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4004 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4004 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4004 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4004 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4004 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4004 = n3026;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4004 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4004 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4004 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4004 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4004 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4004 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4004 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4004 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4004 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4004 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4004 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4004 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4004 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4004 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4004 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4004 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4004 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4004 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4004 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4004 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4004 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4004 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4004 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4004 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4004 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4004 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4004 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4004 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4004 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4004 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4004 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4004 = n2118;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4004 = n2022;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4004 = n1984;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4004 = n1934;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4004 = n1872;
      default: n4004 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4007 = n3991;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4007 = n3954;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4007 = n3900;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4007 = n3857;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4007 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4007 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4007 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4007 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4007 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4007 = n3776;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4007 = n3747;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4007 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4007 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4007 = n3629;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4007 = n3614;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4007 = n3581;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4007 = n3556;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4007 = n3460;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4007 = n3423;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4007 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4007 = n3372;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4007 = n3310;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4007 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4007 = n3216;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4007 = n3158;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4007 = n3134;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4007 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4007 = n3085;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4007 = n3052;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4007 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4007 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4007 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4007 = n2977;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4007 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4007 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4007 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4007 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4007 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4007 = n2798;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4007 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4007 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4007 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4007 = n2675;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4007 = n2640;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4007 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4007 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4007 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4007 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4007 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4007 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4007 = n2498;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4007 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4007 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4007 = n2413;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4007 = n2367;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4007 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4007 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4007 = n2304;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4007 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4007 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4007 = n2268;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4007 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4007 = n2120;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4007 = n2024;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4007 = n1987;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4007 = n1936;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4007 = n1875;
      default: n4007 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4010 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4010 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4010 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4010 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4010 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4010 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4010 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4010 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4010 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4010 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4010 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4010 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4010 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4010 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4010 = n3616;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4010 = n3584;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4010 = n3558;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4010 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4010 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4010 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4010 = n3373;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4010 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4010 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4010 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4010 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4010 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4010 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4010 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4010 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4010 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4010 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4010 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4010 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4010 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4010 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4010 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4010 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4010 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4010 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4010 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4010 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4010 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4010 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4010 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4010 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4010 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4010 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4010 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4010 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4010 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4010 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4010 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4010 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4010 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4010 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4010 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4010 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4010 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4010 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4010 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4010 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4010 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4010 = n2122;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4010 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4010 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4010 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4010 = 1'b0;
      default: n4010 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4013 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4013 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4013 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4013 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4013 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4013 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4013 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4013 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4013 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4013 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4013 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4013 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4013 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4013 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4013 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4013 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4013 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4013 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4013 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4013 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4013 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4013 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4013 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4013 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4013 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4013 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4013 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4013 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4013 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4013 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4013 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4013 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4013 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4013 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4013 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4013 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4013 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4013 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4013 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4013 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4013 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4013 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4013 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4013 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4013 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4013 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4013 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4013 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4013 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4013 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4013 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4013 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4013 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4013 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4013 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4013 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4013 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4013 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4013 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4013 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4013 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4013 = n2231;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4013 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4013 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4013 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4013 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4013 = 1'b0;
      default: n4013 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4016 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4016 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4016 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4016 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4016 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4016 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4016 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4016 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4016 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4016 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4016 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4016 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4016 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4016 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4016 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4016 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4016 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4016 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4016 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4016 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4016 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4016 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4016 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4016 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4016 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4016 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4016 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4016 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4016 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4016 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4016 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4016 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4016 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4016 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4016 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4016 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4016 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4016 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4016 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4016 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4016 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4016 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4016 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4016 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4016 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4016 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4016 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4016 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4016 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4016 = n2528;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4016 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4016 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4016 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4016 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4016 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4016 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4016 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4016 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4016 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4016 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4016 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4016 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4016 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4016 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4016 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4016 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4016 = 1'b0;
      default: n4016 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4019 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4019 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4019 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4019 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4019 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4019 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4019 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4019 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4019 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4019 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4019 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4019 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4019 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4019 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4019 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4019 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4019 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4019 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4019 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4019 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4019 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4019 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4019 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4019 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4019 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4019 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4019 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4019 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4019 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4019 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4019 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4019 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4019 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4019 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4019 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4019 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4019 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4019 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4019 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4019 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4019 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4019 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4019 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4019 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4019 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4019 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4019 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4019 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4019 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4019 = n2530;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4019 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4019 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4019 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4019 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4019 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4019 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4019 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4019 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4019 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4019 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4019 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4019 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4019 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4019 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4019 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4019 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4019 = 1'b0;
      default: n4019 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4022 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4022 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4022 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4022 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4022 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4022 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4022 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4022 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4022 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4022 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4022 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4022 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4022 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4022 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4022 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4022 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4022 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4022 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4022 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4022 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4022 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4022 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4022 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4022 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4022 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4022 = n3137;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4022 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4022 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4022 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4022 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4022 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4022 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4022 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4022 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4022 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4022 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4022 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4022 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4022 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4022 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4022 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4022 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4022 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4022 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4022 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4022 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4022 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4022 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4022 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4022 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4022 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4022 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4022 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4022 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4022 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4022 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4022 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4022 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4022 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4022 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4022 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4022 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4022 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4022 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4022 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4022 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4022 = 1'b0;
      default: n4022 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4024 = n1823;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4024 = n3955;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4024 = n3901;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4024 = n1823;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4024 = n1823;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4024 = n1823;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4024 = n1823;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4024 = n1823;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4024 = n1823;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4024 = n1823;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4024 = n1823;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4024 = n3705;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4024 = n1823;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4024 = n1823;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4024 = n1823;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4024 = n1823;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4024 = n1823;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4024 = n1823;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4024 = n3424;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4024 = n1823;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4024 = n1823;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4024 = n1823;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4024 = n1823;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4024 = n1823;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4024 = n1823;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4024 = n1823;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4024 = n3110;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4024 = n3086;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4024 = n1823;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4024 = n1823;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4024 = n3027;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4024 = n1823;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4024 = n1823;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4024 = n1823;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4024 = n1823;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4024 = n1823;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4024 = n1823;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4024 = n1823;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4024 = n1823;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4024 = n1823;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4024 = n1823;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4024 = n1823;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4024 = n1823;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4024 = n2641;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4024 = n1823;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4024 = n1823;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4024 = n1823;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4024 = n1823;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4024 = n1823;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4024 = n1823;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4024 = n1823;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4024 = n1823;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4024 = n1823;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4024 = n1823;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4024 = n1823;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4024 = n1823;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4024 = n1823;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4024 = n1823;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4024 = n1823;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4024 = n1823;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4024 = n1823;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4024 = n2232;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4024 = n1823;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4024 = n1823;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4024 = n1988;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4024 = n1823;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4024 = n1876;
      default: n4024 = n1823;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4026 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4026 = n3958;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4026 = n3904;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4026 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4026 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4026 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4026 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4026 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4026 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4026 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4026 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4026 = n3706;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4026 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4026 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4026 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4026 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4026 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4026 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4026 = n3427;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4026 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4026 = n3375;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4026 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4026 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4026 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4026 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4026 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4026 = n3119;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4026 = n3088;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4026 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4026 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4026 = n3030;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4026 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4026 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4026 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4026 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4026 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4026 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4026 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4026 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4026 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4026 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4026 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4026 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4026 = n2643;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4026 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4026 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4026 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4026 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4026 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4026 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4026 = n2500;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4026 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4026 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4026 = n2415;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4026 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4026 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4026 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4026 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4026 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4026 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4026 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4026 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4026 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4026 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4026 = n1991;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4026 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4026 = n1879;
      default: n4026 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4029 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4029 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4029 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4029 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4029 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4029 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4029 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4029 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4029 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4029 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4029 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4029 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4029 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4029 = n3632;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4029 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4029 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4029 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4029 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4029 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4029 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4029 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4029 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4029 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4029 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4029 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4029 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4029 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4029 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4029 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4029 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4029 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4029 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4029 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4029 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4029 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4029 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4029 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4029 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4029 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4029 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4029 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4029 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4029 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4029 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4029 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4029 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4029 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4029 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4029 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4029 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4029 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4029 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4029 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4029 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4029 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4029 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4029 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4029 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4029 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4029 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4029 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4029 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4029 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4029 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4029 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4029 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4029 = 1'b0;
      default: n4029 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4032 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4032 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4032 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4032 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4032 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4032 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4032 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4032 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4032 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4032 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4032 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4032 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4032 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4032 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4032 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4032 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4032 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4032 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4032 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4032 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4032 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4032 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4032 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4032 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4032 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4032 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4032 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4032 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4032 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4032 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4032 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4032 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4032 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4032 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4032 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4032 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4032 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4032 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4032 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4032 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4032 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4032 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4032 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4032 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4032 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4032 = n2578;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4032 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4032 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4032 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4032 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4032 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4032 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4032 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4032 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4032 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4032 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4032 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4032 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4032 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4032 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4032 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4032 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4032 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4032 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4032 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4032 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4032 = 1'b0;
      default: n4032 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4035 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4035 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4035 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4035 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4035 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4035 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4035 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4035 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4035 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4035 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4035 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4035 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4035 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4035 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4035 = n3618;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4035 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4035 = n3560;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4035 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4035 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4035 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4035 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4035 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4035 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4035 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4035 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4035 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4035 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4035 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4035 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4035 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4035 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4035 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4035 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4035 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4035 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4035 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4035 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4035 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4035 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4035 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4035 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4035 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4035 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4035 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4035 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4035 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4035 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4035 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4035 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4035 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4035 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4035 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4035 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4035 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4035 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4035 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4035 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4035 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4035 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4035 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4035 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4035 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4035 = n2124;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4035 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4035 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4035 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4035 = 1'b0;
      default: n4035 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4038 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4038 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4038 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4038 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4038 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4038 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4038 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4038 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4038 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4038 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4038 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4038 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4038 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4038 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4038 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4038 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4038 = n3562;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4038 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4038 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4038 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4038 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4038 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4038 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4038 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4038 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4038 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4038 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4038 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4038 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4038 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4038 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4038 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4038 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4038 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4038 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4038 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4038 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4038 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4038 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4038 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4038 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4038 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4038 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4038 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4038 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4038 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4038 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4038 = n2555;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4038 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4038 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4038 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4038 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4038 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4038 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4038 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4038 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4038 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4038 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4038 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4038 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4038 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4038 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4038 = n2126;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4038 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4038 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4038 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4038 = 1'b0;
      default: n4038 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4041 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4041 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4041 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4041 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4041 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4041 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4041 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4041 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4041 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4041 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4041 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4041 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4041 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4041 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4041 = n3620;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4041 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4041 = n3564;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4041 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4041 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4041 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4041 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4041 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4041 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4041 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4041 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4041 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4041 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4041 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4041 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4041 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4041 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4041 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4041 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4041 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4041 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4041 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4041 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4041 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4041 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4041 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4041 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4041 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4041 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4041 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4041 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4041 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4041 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4041 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4041 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4041 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4041 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4041 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4041 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4041 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4041 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4041 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4041 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4041 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4041 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4041 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4041 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4041 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4041 = n2128;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4041 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4041 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4041 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4041 = 1'b0;
      default: n4041 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4044 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4044 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4044 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4044 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4044 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4044 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4044 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4044 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4044 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4044 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4044 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4044 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4044 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4044 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4044 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4044 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4044 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4044 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4044 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4044 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4044 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4044 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4044 = n3275;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4044 = n3218;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4044 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4044 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4044 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4044 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4044 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4044 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4044 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4044 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4044 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4044 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4044 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4044 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4044 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4044 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4044 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4044 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4044 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4044 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4044 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4044 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4044 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4044 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4044 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4044 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4044 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4044 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4044 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4044 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4044 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4044 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4044 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4044 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4044 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4044 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4044 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4044 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4044 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4044 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4044 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4044 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4044 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4044 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4044 = 1'b0;
      default: n4044 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4047 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4047 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4047 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4047 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4047 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4047 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4047 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4047 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4047 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4047 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4047 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4047 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4047 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4047 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4047 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4047 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4047 = n3566;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4047 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4047 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4047 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4047 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4047 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4047 = n3277;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4047 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4047 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4047 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4047 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4047 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4047 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4047 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4047 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4047 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4047 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4047 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4047 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4047 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4047 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4047 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4047 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4047 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4047 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4047 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4047 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4047 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4047 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4047 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4047 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4047 = n2557;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4047 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4047 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4047 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4047 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4047 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4047 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4047 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4047 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4047 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4047 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4047 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4047 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4047 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4047 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4047 = n2130;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4047 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4047 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4047 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4047 = 1'b0;
      default: n4047 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4050 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4050 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4050 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4050 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4050 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4050 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4050 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4050 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4050 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4050 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4050 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4050 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4050 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4050 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4050 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4050 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4050 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4050 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4050 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4050 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4050 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4050 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4050 = n3279;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4050 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4050 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4050 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4050 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4050 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4050 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4050 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4050 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4050 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4050 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4050 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4050 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4050 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4050 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4050 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4050 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4050 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4050 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4050 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4050 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4050 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4050 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4050 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4050 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4050 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4050 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4050 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4050 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4050 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4050 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4050 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4050 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4050 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4050 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4050 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4050 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4050 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4050 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4050 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4050 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4050 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4050 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4050 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4050 = 1'b0;
      default: n4050 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4053 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4053 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4053 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4053 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4053 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4053 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4053 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4053 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4053 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4053 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4053 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4053 = n3708;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4053 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4053 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4053 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4053 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4053 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4053 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4053 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4053 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4053 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4053 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4053 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4053 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4053 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4053 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4053 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4053 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4053 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4053 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4053 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4053 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4053 = n2979;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4053 = n2943;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4053 = n2912;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4053 = n2878;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4053 = n2852;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4053 = n2826;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4053 = n2800;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4053 = n2771;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4053 = n2740;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4053 = n2706;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4053 = n2677;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4053 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4053 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4053 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4053 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4053 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4053 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4053 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4053 = n2502;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4053 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4053 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4053 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4053 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4053 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4053 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4053 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4053 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4053 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4053 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4053 = n2234;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4053 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4053 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4053 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4053 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4053 = 1'b0;
      default: n4053 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4056 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4056 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4056 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4056 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4056 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4056 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4056 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4056 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4056 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4056 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4056 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4056 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4056 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4056 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4056 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4056 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4056 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4056 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4056 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4056 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4056 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4056 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4056 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4056 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4056 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4056 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4056 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4056 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4056 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4056 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4056 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4056 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4056 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4056 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4056 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4056 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4056 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4056 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4056 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4056 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4056 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4056 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4056 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4056 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4056 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4056 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4056 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4056 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4056 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4056 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4056 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4056 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4056 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4056 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4056 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4056 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4056 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4056 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4056 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4056 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4056 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4056 = n2236;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4056 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4056 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4056 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4056 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4056 = 1'b0;
      default: n4056 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4059 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4059 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4059 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4059 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4059 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4059 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4059 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4059 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4059 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4059 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4059 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4059 = n3710;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4059 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4059 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4059 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4059 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4059 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4059 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4059 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4059 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4059 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4059 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4059 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4059 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4059 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4059 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4059 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4059 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4059 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4059 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4059 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4059 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4059 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4059 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4059 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4059 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4059 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4059 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4059 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4059 = n2773;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4059 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4059 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4059 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4059 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4059 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4059 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4059 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4059 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4059 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4059 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4059 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4059 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4059 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4059 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4059 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4059 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4059 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4059 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4059 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4059 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4059 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4059 = n2238;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4059 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4059 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4059 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4059 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4059 = 1'b0;
      default: n4059 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4062 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4062 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4062 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4062 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4062 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4062 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4062 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4062 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4062 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4062 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4062 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4062 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4062 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4062 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4062 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4062 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4062 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4062 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4062 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4062 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4062 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4062 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4062 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4062 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4062 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4062 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4062 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4062 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4062 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4062 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4062 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4062 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4062 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4062 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4062 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4062 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4062 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4062 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4062 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4062 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4062 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4062 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4062 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4062 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4062 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4062 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4062 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4062 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4062 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4062 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4062 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4062 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4062 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4062 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4062 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4062 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4062 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4062 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4062 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4062 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4062 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4062 = n2240;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4062 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4062 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4062 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4062 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4062 = 1'b0;
      default: n4062 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4065 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4065 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4065 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4065 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4065 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4065 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4065 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4065 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4065 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4065 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4065 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4065 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4065 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4065 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4065 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4065 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4065 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4065 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4065 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4065 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4065 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4065 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4065 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4065 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4065 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4065 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4065 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4065 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4065 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4065 = n3042;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4065 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4065 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4065 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4065 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4065 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4065 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4065 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4065 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4065 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4065 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4065 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4065 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4065 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4065 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4065 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4065 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4065 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4065 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4065 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4065 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4065 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4065 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4065 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4065 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4065 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4065 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4065 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4065 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4065 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4065 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4065 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4065 = n2242;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4065 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4065 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4065 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4065 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4065 = 1'b0;
      default: n4065 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4068 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4068 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4068 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4068 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4068 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4068 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4068 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4068 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4068 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4068 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4068 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4068 = n3712;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4068 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4068 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4068 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4068 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4068 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4068 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4068 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4068 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4068 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4068 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4068 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4068 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4068 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4068 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4068 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4068 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4068 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4068 = n3045;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4068 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4068 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4068 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4068 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4068 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4068 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4068 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4068 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4068 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4068 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4068 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4068 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4068 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4068 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4068 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4068 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4068 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4068 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4068 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4068 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4068 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4068 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4068 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4068 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4068 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4068 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4068 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4068 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4068 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4068 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4068 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4068 = n2244;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4068 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4068 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4068 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4068 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4068 = 1'b0;
      default: n4068 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4071 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4071 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4071 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4071 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4071 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4071 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4071 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4071 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4071 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4071 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4071 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4071 = n3714;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4071 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4071 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4071 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4071 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4071 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4071 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4071 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4071 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4071 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4071 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4071 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4071 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4071 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4071 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4071 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4071 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4071 = n3055;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4071 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4071 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4071 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4071 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4071 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4071 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4071 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4071 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4071 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4071 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4071 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4071 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4071 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4071 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4071 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4071 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4071 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4071 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4071 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4071 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4071 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4071 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4071 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4071 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4071 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4071 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4071 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4071 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4071 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4071 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4071 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4071 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4071 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4071 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4071 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4071 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4071 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4071 = 1'b0;
      default: n4071 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4074 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4074 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4074 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4074 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4074 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4074 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4074 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4074 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4074 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4074 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4074 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4074 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4074 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4074 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4074 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4074 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4074 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4074 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4074 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4074 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4074 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4074 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4074 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4074 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4074 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4074 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4074 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4074 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4074 = n3058;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4074 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4074 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4074 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4074 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4074 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4074 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4074 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4074 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4074 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4074 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4074 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4074 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4074 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4074 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4074 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4074 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4074 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4074 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4074 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4074 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4074 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4074 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4074 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4074 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4074 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4074 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4074 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4074 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4074 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4074 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4074 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4074 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4074 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4074 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4074 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4074 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4074 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4074 = 1'b0;
      default: n4074 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4078 = n3993;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4078 = n3961;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4078 = n3906;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4078 = 4'b0111;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4078 = 4'b1100;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4078 = 4'b1100;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4078 = 4'b1100;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4078 = 4'b1100;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4078 = 4'b1100;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4078 = n3779;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4078 = n3750;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4078 = 4'b1100;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4078 = 4'b1100;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4078 = 4'b1100;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4078 = 4'b1100;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4078 = 4'b1100;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4078 = n3568;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4078 = n3462;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4078 = n3430;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4078 = 4'b1100;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4078 = 4'b1100;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4078 = 4'b1100;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4078 = 4'b1100;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4078 = 4'b1100;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4078 = 4'b1100;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4078 = 4'b1100;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4078 = 4'b1100;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4078 = 4'b1100;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4078 = 4'b1100;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4078 = 4'b1100;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4078 = 4'b1100;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4078 = 4'b1100;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4078 = 4'b1100;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4078 = 4'b1100;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4078 = 4'b1100;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4078 = 4'b1100;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4078 = 4'b1100;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4078 = 4'b1100;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4078 = 4'b1100;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4078 = 4'b1100;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4078 = 4'b1100;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4078 = 4'b1100;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4078 = 4'b1100;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4078 = n2646;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4078 = 4'b1100;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4078 = 4'b1100;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4078 = 4'b1100;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4078 = 4'b1100;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4078 = 4'b1100;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4078 = 4'b1100;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4078 = n2504;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4078 = 4'b1100;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4078 = 4'b1100;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4078 = n2418;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4078 = n2369;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4078 = 4'b1100;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4078 = 4'b1100;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4078 = n2307;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4078 = 4'b1100;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4078 = 4'b1100;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4078 = n2271;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4078 = 4'b1100;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4078 = n2132;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4078 = n2026;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4078 = n1994;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4078 = n1938;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4078 = n1882;
      default: n4078 = 4'b1100;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4081 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4081 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4081 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4081 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4081 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4081 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4081 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4081 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4081 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4081 = n3781;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4081 = n3752;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4081 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4081 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4081 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4081 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4081 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4081 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4081 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4081 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4081 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4081 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4081 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4081 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4081 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4081 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4081 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4081 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4081 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4081 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4081 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4081 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4081 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4081 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4081 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4081 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4081 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4081 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4081 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4081 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4081 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4081 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4081 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4081 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4081 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4081 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4081 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4081 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4081 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4081 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4081 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4081 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4081 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4081 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4081 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4081 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4081 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4081 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4081 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4081 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4081 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4081 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4081 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4081 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4081 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4081 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4081 = n1940;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4081 = n1884;
      default: n4081 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4084 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4084 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4084 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4084 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4084 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4084 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4084 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4084 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4084 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4084 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4084 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4084 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4084 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4084 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4084 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4084 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4084 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4084 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4084 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4084 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4084 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4084 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4084 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4084 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4084 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4084 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4084 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4084 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4084 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4084 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4084 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4084 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4084 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4084 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4084 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4084 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4084 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4084 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4084 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4084 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4084 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4084 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4084 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4084 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4084 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4084 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4084 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4084 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4084 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4084 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4084 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4084 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4084 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4084 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4084 = n2373;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4084 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4084 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4084 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4084 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4084 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4084 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4084 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4084 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4084 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4084 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4084 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4084 = 1'b0;
      default: n4084 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4087 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4087 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4087 = n3908;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4087 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4087 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4087 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4087 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4087 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4087 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4087 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4087 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4087 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4087 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4087 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4087 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4087 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4087 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4087 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4087 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4087 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4087 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4087 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4087 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4087 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4087 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4087 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4087 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4087 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4087 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4087 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4087 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4087 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4087 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4087 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4087 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4087 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4087 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4087 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4087 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4087 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4087 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4087 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4087 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4087 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4087 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4087 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4087 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4087 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4087 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4087 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4087 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4087 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4087 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4087 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4087 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4087 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4087 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4087 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4087 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4087 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4087 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4087 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4087 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4087 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4087 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4087 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4087 = 1'b0;
      default: n4087 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4090 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4090 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4090 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4090 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4090 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4090 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4090 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4090 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4090 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4090 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4090 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4090 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4090 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4090 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4090 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4090 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4090 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4090 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4090 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4090 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4090 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4090 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4090 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4090 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4090 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4090 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4090 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4090 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4090 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4090 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4090 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4090 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4090 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4090 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4090 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4090 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4090 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4090 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4090 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4090 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4090 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4090 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4090 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4090 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4090 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4090 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4090 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4090 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4090 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4090 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4090 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4090 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4090 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4090 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4090 = n2376;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4090 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4090 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4090 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4090 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4090 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4090 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4090 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4090 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4090 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4090 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4090 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4090 = 1'b0;
      default: n4090 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4093 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4093 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4093 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4093 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4093 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4093 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4093 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4093 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4093 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4093 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4093 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4093 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4093 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4093 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4093 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4093 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4093 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4093 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4093 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4093 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4093 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4093 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4093 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4093 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4093 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4093 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4093 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4093 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4093 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4093 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4093 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4093 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4093 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4093 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4093 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4093 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4093 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4093 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4093 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4093 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4093 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4093 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4093 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4093 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4093 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4093 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4093 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4093 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4093 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4093 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4093 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4093 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4093 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4093 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4093 = n2379;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4093 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4093 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4093 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4093 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4093 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4093 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4093 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4093 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4093 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4093 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4093 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4093 = 1'b0;
      default: n4093 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4097 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4097 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4097 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4097 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4097 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4097 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4097 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4097 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4097 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4097 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4097 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4097 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4097 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4097 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4097 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4097 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4097 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4097 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4097 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4097 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4097 = 1'b1;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4097 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4097 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4097 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4097 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4097 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4097 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4097 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4097 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4097 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4097 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4097 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4097 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4097 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4097 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4097 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4097 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4097 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4097 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4097 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4097 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4097 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4097 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4097 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4097 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4097 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4097 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4097 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4097 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4097 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4097 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4097 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4097 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4097 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4097 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4097 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4097 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4097 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4097 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4097 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4097 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4097 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4097 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4097 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4097 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4097 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4097 = 1'b0;
      default: n4097 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4102 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4102 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4102 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4102 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4102 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4102 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4102 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4102 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4102 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4102 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4102 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4102 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4102 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4102 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4102 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4102 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4102 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4102 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4102 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4102 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4102 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4102 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4102 = 1'b1;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4102 = 1'b1;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4102 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4102 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4102 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4102 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4102 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4102 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4102 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4102 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4102 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4102 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4102 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4102 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4102 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4102 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4102 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4102 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4102 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4102 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4102 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4102 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4102 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4102 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4102 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4102 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4102 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4102 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4102 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4102 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4102 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4102 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4102 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4102 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4102 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4102 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4102 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4102 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4102 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4102 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4102 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4102 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4102 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4102 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4102 = 1'b0;
      default: n4102 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4106 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4106 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4106 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4106 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4106 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4106 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4106 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4106 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4106 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4106 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4106 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4106 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4106 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4106 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4106 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4106 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4106 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4106 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4106 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4106 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4106 = n3321;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4106 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4106 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4106 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4106 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4106 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4106 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4106 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4106 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4106 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4106 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4106 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4106 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4106 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4106 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4106 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4106 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4106 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4106 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4106 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4106 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4106 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4106 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4106 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4106 = 1'b1;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4106 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4106 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4106 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4106 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4106 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4106 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4106 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4106 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4106 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4106 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4106 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4106 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4106 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4106 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4106 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4106 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4106 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4106 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4106 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4106 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4106 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4106 = 1'b0;
      default: n4106 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4109 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4109 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4109 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4109 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4109 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4109 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4109 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4109 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4109 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4109 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4109 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4109 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4109 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4109 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4109 = n3591;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4109 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4109 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4109 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4109 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4109 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4109 = n3324;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4109 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4109 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4109 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4109 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4109 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4109 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4109 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4109 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4109 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4109 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4109 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4109 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4109 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4109 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4109 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4109 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4109 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4109 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4109 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4109 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4109 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4109 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4109 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4109 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4109 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4109 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4109 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4109 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4109 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4109 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4109 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4109 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4109 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4109 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4109 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4109 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4109 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4109 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4109 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4109 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4109 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4109 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4109 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4109 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4109 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4109 = 1'b0;
      default: n4109 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4112 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4112 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4112 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4112 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4112 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4112 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4112 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4112 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4112 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4112 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4112 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4112 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4112 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4112 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4112 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4112 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4112 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4112 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4112 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4112 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4112 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4112 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4112 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4112 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4112 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4112 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4112 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4112 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4112 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4112 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4112 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4112 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4112 = n2981;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4112 = n2945;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4112 = n2914;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4112 = n2880;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4112 = n2854;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4112 = n2828;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4112 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4112 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4112 = n2742;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4112 = n2708;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4112 = n2679;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4112 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4112 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4112 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4112 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4112 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4112 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4112 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4112 = n2506;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4112 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4112 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4112 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4112 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4112 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4112 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4112 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4112 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4112 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4112 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4112 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4112 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4112 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4112 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4112 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4112 = 1'b0;
      default: n4112 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4122 = 4'b0000;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4122 = 4'b0000;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4122 = 4'b0000;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4122 = 4'b0000;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4122 = 4'b0000;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4122 = 4'b0000;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4122 = 4'b0000;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4122 = 4'b0000;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4122 = 4'b0000;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4122 = 4'b0000;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4122 = 4'b0000;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4122 = 4'b0000;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4122 = 4'b0000;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4122 = 4'b0000;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4122 = 4'b0000;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4122 = 4'b0000;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4122 = 4'b0000;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4122 = 4'b0000;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4122 = 4'b0000;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4122 = 4'b0000;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4122 = 4'b0000;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4122 = 4'b0000;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4122 = 4'b0000;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4122 = 4'b0000;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4122 = 4'b0000;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4122 = 4'b0000;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4122 = 4'b0000;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4122 = 4'b0000;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4122 = 4'b0000;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4122 = 4'b0000;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4122 = 4'b0000;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4122 = 4'b0000;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4122 = 4'b0001;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4122 = 4'b1000;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4122 = n2889;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4122 = 4'b1010;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4122 = 4'b1001;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4122 = 4'b0101;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4122 = 4'b0000;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4122 = 4'b0000;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4122 = n2744;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4122 = 4'b0010;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4122 = 4'b0000;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4122 = 4'b0000;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4122 = 4'b0000;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4122 = 4'b0000;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4122 = 4'b0000;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4122 = 4'b0000;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4122 = 4'b0000;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4122 = 4'b0000;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4122 = n2508;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4122 = 4'b0000;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4122 = 4'b0000;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4122 = 4'b0000;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4122 = 4'b0000;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4122 = 4'b0000;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4122 = 4'b0000;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4122 = 4'b0000;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4122 = 4'b0000;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4122 = 4'b0000;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4122 = 4'b0000;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4122 = 4'b0000;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4122 = 4'b0000;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4122 = 4'b0000;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4122 = 4'b0000;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4122 = 4'b0000;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4122 = 4'b0000;
      default: n4122 = 4'b0000;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:133:5 */
  assign n4124 = opc_opcode_q[5]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4125 = n4124;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4125 = n4124;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4125 = n4124;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4125 = n4124;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4125 = n4124;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4125 = n4124;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4125 = n4124;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4125 = n4124;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4125 = n4124;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4125 = n4124;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4125 = n4124;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4125 = n4124;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4125 = n4124;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4125 = n4124;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4125 = n4124;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4125 = n4124;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4125 = n4124;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4125 = n4124;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4125 = n4124;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4125 = n4124;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4125 = n4124;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4125 = n4124;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4125 = n4124;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4125 = n4124;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4125 = n4124;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4125 = n4124;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4125 = n4124;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4125 = n4124;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4125 = n4124;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4125 = n4124;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4125 = n4124;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4125 = n4124;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4125 = n2963;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4125 = n4124;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4125 = n2898;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4125 = n4124;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4125 = n4124;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4125 = n4124;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4125 = n4124;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4125 = n4124;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4125 = n4124;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4125 = n2692;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4125 = n4124;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4125 = n4124;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4125 = n4124;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4125 = n4124;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4125 = n4124;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4125 = n4124;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4125 = n4124;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4125 = n4124;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4125 = n2510;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4125 = n4124;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4125 = n4124;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4125 = n4124;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4125 = n4124;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4125 = n4124;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4125 = n4124;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4125 = n4124;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4125 = n4124;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4125 = n4124;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4125 = n4124;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4125 = n4124;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4125 = n4124;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4125 = n4124;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4125 = n4124;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4125 = n4124;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4125 = n4124;
      default: n4125 = n4124;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:133:5 */
  assign n4126 = opc_opcode_q[7:6]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4128 = 2'b01;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4128 = n3963;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4128 = n3910;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4128 = 2'b01;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4128 = 2'b01;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4128 = 2'b01;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4128 = 2'b01;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4128 = 2'b01;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4128 = 2'b01;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4128 = 2'b01;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4128 = 2'b01;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4128 = n3716;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4128 = 2'b01;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4128 = 2'b01;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4128 = 2'b01;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4128 = 2'b01;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4128 = 2'b01;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4128 = 2'b01;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4128 = n3432;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4128 = 2'b01;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4128 = 2'b01;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4128 = 2'b01;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4128 = 2'b01;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4128 = 2'b01;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4128 = 2'b01;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4128 = 2'b01;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4128 = n3121;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4128 = n3090;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4128 = 2'b01;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4128 = 2'b01;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4128 = n3032;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4128 = 2'b01;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4128 = 2'b01;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4128 = 2'b01;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4128 = 2'b01;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4128 = 2'b01;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4128 = 2'b01;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4128 = 2'b01;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4128 = 2'b01;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4128 = 2'b01;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4128 = 2'b01;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4128 = 2'b01;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4128 = 2'b01;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4128 = n2648;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4128 = 2'b01;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4128 = 2'b01;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4128 = 2'b01;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4128 = 2'b01;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4128 = 2'b01;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4128 = 2'b01;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4128 = 2'b01;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4128 = 2'b01;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4128 = 2'b01;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4128 = 2'b01;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4128 = 2'b01;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4128 = 2'b01;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4128 = 2'b01;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4128 = 2'b01;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4128 = 2'b01;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4128 = 2'b01;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4128 = 2'b01;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4128 = n2246;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4128 = 2'b01;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4128 = 2'b01;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4128 = n1996;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4128 = 2'b01;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4128 = n1886;
      default: n4128 = 2'b01;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4131 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4131 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4131 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4131 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4131 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4131 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4131 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4131 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4131 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4131 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4131 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4131 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4131 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4131 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4131 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4131 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4131 = n3570;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4131 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4131 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4131 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4131 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4131 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4131 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4131 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4131 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4131 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4131 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4131 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4131 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4131 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4131 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4131 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4131 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4131 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4131 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4131 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4131 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4131 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4131 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4131 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4131 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4131 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4131 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4131 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4131 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4131 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4131 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4131 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4131 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4131 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4131 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4131 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4131 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4131 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4131 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4131 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4131 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4131 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4131 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4131 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4131 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4131 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4131 = n2134;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4131 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4131 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4131 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4131 = 1'b0;
      default: n4131 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4134 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4134 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4134 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4134 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4134 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4134 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4134 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4134 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4134 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4134 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4134 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4134 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4134 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4134 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4134 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4134 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4134 = n3572;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4134 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4134 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4134 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4134 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4134 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4134 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4134 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4134 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4134 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4134 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4134 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4134 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4134 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4134 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4134 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4134 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4134 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4134 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4134 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4134 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4134 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4134 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4134 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4134 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4134 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4134 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4134 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4134 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4134 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4134 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4134 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4134 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4134 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4134 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4134 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4134 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4134 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4134 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4134 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4134 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4134 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4134 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4134 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4134 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4134 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4134 = n2136;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4134 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4134 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4134 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4134 = 1'b0;
      default: n4134 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4137 = 2'b00;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4137 = 2'b00;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4137 = 2'b00;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4137 = 2'b00;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4137 = 2'b00;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4137 = 2'b00;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4137 = 2'b00;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4137 = 2'b00;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4137 = 2'b00;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4137 = 2'b00;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4137 = 2'b00;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4137 = 2'b00;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4137 = 2'b00;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4137 = 2'b00;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4137 = 2'b00;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4137 = 2'b00;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4137 = 2'b00;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4137 = 2'b00;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4137 = 2'b00;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4137 = 2'b00;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4137 = 2'b00;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4137 = n3312;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4137 = 2'b00;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4137 = 2'b00;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4137 = 2'b00;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4137 = 2'b00;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4137 = 2'b00;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4137 = 2'b00;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4137 = 2'b00;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4137 = 2'b00;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4137 = 2'b00;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4137 = 2'b00;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4137 = 2'b00;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4137 = 2'b00;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4137 = 2'b00;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4137 = 2'b00;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4137 = 2'b00;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4137 = 2'b00;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4137 = n2802;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4137 = 2'b00;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4137 = 2'b00;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4137 = 2'b00;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4137 = 2'b00;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4137 = 2'b00;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4137 = 2'b00;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4137 = 2'b00;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4137 = 2'b00;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4137 = 2'b00;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4137 = 2'b00;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4137 = 2'b00;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4137 = 2'b00;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4137 = 2'b00;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4137 = 2'b00;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4137 = 2'b00;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4137 = 2'b00;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4137 = 2'b00;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4137 = 2'b00;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4137 = 2'b00;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4137 = 2'b00;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4137 = 2'b00;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4137 = 2'b00;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4137 = 2'b00;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4137 = 2'b00;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4137 = 2'b00;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4137 = 2'b00;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4137 = 2'b00;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4137 = 2'b00;
      default: n4137 = 2'b00;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4140 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4140 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4140 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4140 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4140 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4140 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4140 = n3822;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4140 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4140 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4140 = n3783;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4140 = n3754;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4140 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4140 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4140 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4140 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4140 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4140 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4140 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4140 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4140 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4140 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4140 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4140 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4140 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4140 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4140 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4140 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4140 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4140 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4140 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4140 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4140 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4140 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4140 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4140 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4140 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4140 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4140 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4140 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4140 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4140 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4140 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4140 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4140 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4140 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4140 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4140 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4140 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4140 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4140 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4140 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4140 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4140 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4140 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4140 = n2381;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4140 = n2334;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4140 = n2314;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4140 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4140 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4140 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4140 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4140 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4140 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4140 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4140 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4140 = n1942;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4140 = n1888;
      default: n4140 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4143 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4143 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4143 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4143 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4143 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4143 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4143 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4143 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4143 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4143 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4143 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4143 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4143 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4143 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4143 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4143 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4143 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4143 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4143 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4143 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4143 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4143 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4143 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4143 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4143 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4143 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4143 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4143 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4143 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4143 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4143 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4143 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4143 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4143 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4143 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4143 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4143 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4143 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4143 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4143 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4143 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4143 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4143 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4143 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4143 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4143 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4143 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4143 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4143 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4143 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4143 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4143 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4143 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4143 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4143 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4143 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4143 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4143 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4143 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4143 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4143 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4143 = n2248;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4143 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4143 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4143 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4143 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4143 = 1'b0;
      default: n4143 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4146 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4146 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4146 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4146 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4146 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4146 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4146 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4146 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4146 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4146 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4146 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4146 = n3718;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4146 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4146 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4146 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4146 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4146 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4146 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4146 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4146 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4146 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4146 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4146 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4146 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4146 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4146 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4146 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4146 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4146 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4146 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4146 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4146 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4146 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4146 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4146 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4146 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4146 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4146 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4146 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4146 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4146 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4146 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4146 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4146 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4146 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4146 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4146 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4146 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4146 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4146 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4146 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4146 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4146 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4146 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4146 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4146 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4146 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4146 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4146 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4146 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4146 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4146 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4146 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4146 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4146 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4146 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4146 = 1'b0;
      default: n4146 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4149 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4149 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4149 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4149 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4149 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4149 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4149 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4149 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4149 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4149 = n3785;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4149 = n3756;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4149 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4149 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4149 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4149 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4149 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4149 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4149 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4149 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4149 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4149 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4149 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4149 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4149 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4149 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4149 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4149 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4149 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4149 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4149 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4149 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4149 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4149 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4149 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4149 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4149 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4149 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4149 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4149 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4149 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4149 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4149 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4149 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4149 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4149 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4149 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4149 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4149 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4149 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4149 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4149 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4149 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4149 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4149 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4149 = n2384;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4149 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4149 = n2317;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4149 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4149 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4149 = n2278;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4149 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4149 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4149 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4149 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4149 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4149 = n1944;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4149 = n1891;
      default: n4149 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4152 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4152 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4152 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4152 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4152 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4152 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4152 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4152 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4152 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4152 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4152 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4152 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4152 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4152 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4152 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4152 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4152 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4152 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4152 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4152 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4152 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4152 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4152 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4152 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4152 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4152 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4152 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4152 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4152 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4152 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4152 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4152 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4152 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4152 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4152 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4152 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4152 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4152 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4152 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4152 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4152 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4152 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4152 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4152 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4152 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4152 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4152 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4152 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4152 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4152 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4152 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4152 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4152 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4152 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4152 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4152 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4152 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4152 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4152 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4152 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4152 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4152 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4152 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4152 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4152 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4152 = n1946;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4152 = n1894;
      default: n4152 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4155 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4155 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4155 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4155 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4155 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4155 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4155 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4155 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4155 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4155 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4155 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4155 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4155 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4155 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4155 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4155 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4155 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4155 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4155 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4155 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4155 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4155 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4155 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4155 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4155 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4155 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4155 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4155 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4155 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4155 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4155 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4155 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4155 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4155 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4155 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4155 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4155 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4155 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4155 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4155 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4155 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4155 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4155 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4155 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4155 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4155 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4155 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4155 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4155 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4155 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4155 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4155 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4155 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4155 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4155 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4155 = n2336;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4155 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4155 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4155 = n2292;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4155 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4155 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4155 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4155 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4155 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4155 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4155 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4155 = 1'b0;
      default: n4155 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4158 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4158 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4158 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4158 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4158 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4158 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4158 = n3825;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4158 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4158 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4158 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4158 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4158 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4158 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4158 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4158 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4158 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4158 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4158 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4158 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4158 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4158 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4158 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4158 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4158 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4158 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4158 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4158 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4158 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4158 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4158 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4158 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4158 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4158 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4158 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4158 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4158 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4158 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4158 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4158 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4158 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4158 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4158 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4158 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4158 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4158 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4158 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4158 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4158 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4158 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4158 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4158 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4158 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4158 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4158 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4158 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4158 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4158 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4158 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4158 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4158 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4158 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4158 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4158 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4158 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4158 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4158 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4158 = 1'b0;
      default: n4158 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4161 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4161 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4161 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4161 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4161 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4161 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4161 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4161 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4161 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4161 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4161 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4161 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4161 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4161 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4161 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4161 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4161 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4161 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4161 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4161 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4161 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4161 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4161 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4161 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4161 = n3160;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4161 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4161 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4161 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4161 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4161 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4161 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4161 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4161 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4161 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4161 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4161 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4161 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4161 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4161 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4161 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4161 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4161 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4161 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4161 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4161 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4161 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4161 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4161 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4161 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4161 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4161 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4161 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4161 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4161 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4161 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4161 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4161 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4161 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4161 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4161 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4161 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4161 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4161 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4161 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4161 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4161 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4161 = 1'b0;
      default: n4161 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4164 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4164 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4164 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4164 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4164 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4164 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4164 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4164 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4164 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4164 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4164 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4164 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4164 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4164 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4164 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4164 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4164 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4164 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4164 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4164 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4164 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4164 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4164 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4164 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4164 = n3162;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4164 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4164 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4164 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4164 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4164 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4164 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4164 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4164 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4164 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4164 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4164 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4164 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4164 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4164 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4164 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4164 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4164 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4164 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4164 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4164 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4164 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4164 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4164 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4164 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4164 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4164 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4164 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4164 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4164 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4164 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4164 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4164 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4164 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4164 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4164 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4164 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4164 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4164 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4164 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4164 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4164 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4164 = 1'b0;
      default: n4164 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4167 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4167 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4167 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4167 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4167 = n3845;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4167 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4167 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4167 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4167 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4167 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4167 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4167 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4167 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4167 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4167 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4167 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4167 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4167 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4167 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4167 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4167 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4167 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4167 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4167 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4167 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4167 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4167 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4167 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4167 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4167 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4167 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4167 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4167 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4167 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4167 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4167 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4167 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4167 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4167 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4167 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4167 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4167 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4167 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4167 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4167 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4167 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4167 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4167 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4167 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4167 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4167 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4167 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4167 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4167 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4167 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4167 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4167 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4167 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4167 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4167 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4167 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4167 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4167 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4167 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4167 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4167 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4167 = 1'b0;
      default: n4167 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4170 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4170 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4170 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4170 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4170 = n3847;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4170 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4170 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4170 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4170 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4170 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4170 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4170 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4170 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4170 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4170 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4170 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4170 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4170 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4170 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4170 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4170 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4170 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4170 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4170 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4170 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4170 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4170 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4170 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4170 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4170 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4170 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4170 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4170 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4170 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4170 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4170 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4170 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4170 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4170 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4170 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4170 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4170 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4170 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4170 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4170 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4170 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4170 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4170 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4170 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4170 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4170 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4170 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4170 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4170 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4170 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4170 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4170 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4170 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4170 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4170 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4170 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4170 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4170 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4170 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4170 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4170 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4170 = 1'b0;
      default: n4170 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4173 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4173 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4173 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4173 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4173 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4173 = n3832;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4173 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4173 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4173 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4173 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4173 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4173 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4173 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4173 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4173 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4173 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4173 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4173 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4173 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4173 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4173 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4173 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4173 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4173 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4173 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4173 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4173 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4173 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4173 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4173 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4173 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4173 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4173 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4173 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4173 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4173 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4173 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4173 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4173 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4173 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4173 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4173 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4173 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4173 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4173 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4173 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4173 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4173 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4173 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4173 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4173 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4173 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4173 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4173 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4173 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4173 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4173 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4173 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4173 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4173 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4173 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4173 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4173 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4173 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4173 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4173 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4173 = 1'b0;
      default: n4173 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4176 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4176 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4176 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4176 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4176 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4176 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4176 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4176 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4176 = n3798;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4176 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4176 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4176 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4176 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4176 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4176 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4176 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4176 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4176 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4176 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4176 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4176 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4176 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4176 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4176 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4176 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4176 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4176 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4176 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4176 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4176 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4176 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4176 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4176 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4176 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4176 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4176 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4176 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4176 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4176 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4176 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4176 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4176 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4176 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4176 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4176 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4176 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4176 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4176 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4176 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4176 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4176 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4176 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4176 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4176 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4176 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4176 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4176 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4176 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4176 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4176 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4176 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4176 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4176 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4176 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4176 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4176 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4176 = 1'b0;
      default: n4176 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4179 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4179 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4179 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4179 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4179 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4179 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4179 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4179 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4179 = n3800;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4179 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4179 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4179 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4179 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4179 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4179 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4179 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4179 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4179 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4179 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4179 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4179 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4179 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4179 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4179 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4179 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4179 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4179 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4179 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4179 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4179 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4179 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4179 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4179 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4179 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4179 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4179 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4179 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4179 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4179 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4179 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4179 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4179 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4179 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4179 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4179 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4179 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4179 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4179 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4179 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4179 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4179 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4179 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4179 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4179 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4179 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4179 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4179 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4179 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4179 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4179 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4179 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4179 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4179 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4179 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4179 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4179 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4179 = 1'b0;
      default: n4179 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4182 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4182 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4182 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4182 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4182 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4182 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4182 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4182 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4182 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4182 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4182 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4182 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4182 = n3643;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4182 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4182 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4182 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4182 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4182 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4182 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4182 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4182 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4182 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4182 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4182 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4182 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4182 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4182 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4182 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4182 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4182 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4182 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4182 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4182 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4182 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4182 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4182 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4182 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4182 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4182 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4182 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4182 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4182 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4182 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4182 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4182 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4182 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4182 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4182 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4182 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4182 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4182 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4182 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4182 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4182 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4182 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4182 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4182 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4182 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4182 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4182 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4182 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4182 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4182 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4182 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4182 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4182 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4182 = 1'b0;
      default: n4182 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4207 = 1'b1;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4207 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4207 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4207 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4207 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4207 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4207 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4207 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4207 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4207 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4207 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4207 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4207 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4207 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4207 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4207 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4207 = 1'b1;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4207 = 1'b1;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4207 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4207 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4207 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4207 = 1'b1;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4207 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4207 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4207 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4207 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4207 = 1'b1;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4207 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4207 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4207 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4207 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4207 = 1'b1;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4207 = 1'b1;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4207 = 1'b1;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4207 = 1'b1;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4207 = 1'b1;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4207 = 1'b1;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4207 = 1'b1;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4207 = 1'b1;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4207 = 1'b1;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4207 = 1'b1;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4207 = 1'b1;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4207 = 1'b1;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4207 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4207 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4207 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4207 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4207 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4207 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4207 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4207 = 1'b1;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4207 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4207 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4207 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4207 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4207 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4207 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4207 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4207 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4207 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4207 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4207 = 1'b1;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4207 = 1'b1;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4207 = 1'b1;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4207 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4207 = 1'b1;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4207 = 1'b0;
      default: n4207 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4210 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4210 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4210 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4210 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4210 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4210 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4210 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4210 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4210 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4210 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4210 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4210 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4210 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4210 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4210 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4210 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4210 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4210 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4210 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4210 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4210 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4210 = n3314;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4210 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4210 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4210 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4210 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4210 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4210 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4210 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4210 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4210 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4210 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4210 = n2985;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4210 = n2947;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4210 = n2918;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4210 = n2882;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4210 = n2856;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4210 = n2830;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4210 = n2804;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4210 = n2775;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4210 = n2746;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4210 = n2712;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4210 = n2681;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4210 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4210 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4210 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4210 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4210 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4210 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4210 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4210 = n2512;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4210 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4210 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4210 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4210 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4210 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4210 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4210 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4210 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4210 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4210 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4210 = n2250;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4210 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4210 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4210 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4210 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4210 = 1'b0;
      default: n4210 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4213 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4213 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4213 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4213 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4213 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4213 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4213 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4213 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4213 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4213 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4213 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4213 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4213 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4213 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4213 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4213 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4213 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4213 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4213 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4213 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4213 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4213 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4213 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4213 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4213 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4213 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4213 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4213 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4213 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4213 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4213 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4213 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4213 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4213 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4213 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4213 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4213 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4213 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4213 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4213 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4213 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4213 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4213 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4213 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4213 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4213 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4213 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4213 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4213 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4213 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4213 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4213 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4213 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4213 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4213 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4213 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4213 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4213 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4213 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4213 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4213 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4213 = n2252;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4213 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4213 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4213 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4213 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4213 = 1'b0;
      default: n4213 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4216 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4216 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4216 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4216 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4216 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4216 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4216 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4216 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4216 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4216 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4216 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4216 = n3720;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4216 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4216 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4216 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4216 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4216 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4216 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4216 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4216 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4216 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4216 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4216 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4216 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4216 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4216 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4216 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4216 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4216 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4216 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4216 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4216 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4216 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4216 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4216 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4216 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4216 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4216 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4216 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4216 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4216 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4216 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4216 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4216 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4216 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4216 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4216 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4216 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4216 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4216 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4216 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4216 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4216 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4216 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4216 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4216 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4216 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4216 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4216 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4216 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4216 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4216 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4216 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4216 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4216 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4216 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4216 = 1'b0;
      default: n4216 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4219 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4219 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4219 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4219 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4219 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4219 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4219 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4219 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4219 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4219 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4219 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4219 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4219 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4219 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4219 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4219 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4219 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4219 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4219 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4219 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4219 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4219 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4219 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4219 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4219 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4219 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4219 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4219 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4219 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4219 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4219 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4219 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4219 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4219 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4219 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4219 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4219 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4219 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4219 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4219 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4219 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4219 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4219 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4219 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4219 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4219 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4219 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4219 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4219 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4219 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4219 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4219 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4219 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4219 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4219 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4219 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4219 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4219 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4219 = n2294;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4219 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4219 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4219 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4219 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4219 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4219 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4219 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4219 = 1'b0;
      default: n4219 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4222 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4222 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4222 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4222 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4222 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4222 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4222 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4222 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4222 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4222 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4222 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4222 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4222 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4222 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4222 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4222 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4222 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4222 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4222 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4222 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4222 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4222 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4222 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4222 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4222 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4222 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4222 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4222 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4222 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4222 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4222 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4222 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4222 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4222 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4222 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4222 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4222 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4222 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4222 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4222 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4222 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4222 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4222 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4222 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4222 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4222 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4222 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4222 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4222 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4222 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4222 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4222 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4222 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4222 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4222 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4222 = n2338;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4222 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4222 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4222 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4222 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4222 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4222 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4222 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4222 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4222 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4222 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4222 = 1'b0;
      default: n4222 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4225 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4225 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4225 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4225 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4225 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4225 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4225 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4225 = n3813;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4225 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4225 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4225 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4225 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4225 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4225 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4225 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4225 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4225 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4225 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4225 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4225 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4225 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4225 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4225 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4225 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4225 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4225 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4225 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4225 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4225 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4225 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4225 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4225 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4225 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4225 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4225 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4225 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4225 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4225 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4225 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4225 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4225 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4225 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4225 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4225 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4225 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4225 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4225 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4225 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4225 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4225 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4225 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4225 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4225 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4225 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4225 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4225 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4225 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4225 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4225 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4225 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4225 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4225 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4225 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4225 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4225 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4225 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4225 = 1'b0;
      default: n4225 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4228 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4228 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4228 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4228 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4228 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4228 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4228 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4228 = n3815;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4228 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4228 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4228 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4228 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4228 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4228 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4228 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4228 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4228 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4228 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4228 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4228 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4228 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4228 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4228 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4228 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4228 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4228 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4228 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4228 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4228 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4228 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4228 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4228 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4228 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4228 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4228 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4228 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4228 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4228 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4228 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4228 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4228 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4228 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4228 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4228 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4228 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4228 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4228 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4228 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4228 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4228 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4228 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4228 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4228 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4228 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4228 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4228 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4228 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4228 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4228 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4228 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4228 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4228 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4228 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4228 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4228 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4228 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4228 = 1'b0;
      default: n4228 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4231 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4231 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4231 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4231 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4231 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4231 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4231 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4231 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4231 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4231 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4231 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4231 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4231 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4231 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4231 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4231 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4231 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4231 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4231 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4231 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4231 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4231 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4231 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4231 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4231 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4231 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4231 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4231 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4231 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4231 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4231 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4231 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4231 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4231 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4231 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4231 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4231 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4231 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4231 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4231 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4231 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4231 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4231 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4231 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4231 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4231 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4231 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4231 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4231 = n2537;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4231 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4231 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4231 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4231 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4231 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4231 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4231 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4231 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4231 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4231 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4231 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4231 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4231 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4231 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4231 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4231 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4231 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4231 = 1'b0;
      default: n4231 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4233 = n1827;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4233 = n1827;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4233 = n1827;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4233 = n1827;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4233 = n1827;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4233 = n1827;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4233 = n1827;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4233 = n1827;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4233 = n1827;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4233 = n1827;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4233 = n1827;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4233 = n1827;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4233 = n1827;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4233 = n1827;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4233 = n1827;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4233 = n1827;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4233 = n1827;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4233 = n1827;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4233 = n1827;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4233 = n1827;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4233 = n1827;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4233 = n1827;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4233 = n3281;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4233 = n3220;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4233 = n1827;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4233 = n1827;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4233 = n1827;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4233 = n1827;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4233 = n1827;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4233 = n1827;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4233 = n1827;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4233 = n1827;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4233 = n1827;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4233 = n1827;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4233 = n1827;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4233 = n1827;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4233 = n1827;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4233 = n1827;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4233 = n1827;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4233 = n2776;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4233 = n1827;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4233 = n1827;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4233 = n1827;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4233 = n1827;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4233 = n1827;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4233 = n1827;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4233 = n1827;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4233 = n1827;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4233 = n1827;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4233 = n1827;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4233 = n1827;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4233 = n1827;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4233 = n1827;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4233 = n1827;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4233 = n1827;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4233 = n1827;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4233 = n1827;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4233 = n1827;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4233 = n1827;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4233 = n1827;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4233 = n1827;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4233 = n2253;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4233 = n1827;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4233 = n1827;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4233 = n1827;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4233 = n1827;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4233 = n1827;
      default: n4233 = n1827;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4234 = n1831;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4234 = n1831;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4234 = n1831;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4234 = n1831;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4234 = n1831;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4234 = n1831;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4234 = n1831;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4234 = n1831;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4234 = n1831;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4234 = n1831;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4234 = n1831;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4234 = n1831;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4234 = n1831;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4234 = n1831;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4234 = n1831;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4234 = n1831;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4234 = n1831;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4234 = n1831;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4234 = n1831;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4234 = n1831;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4234 = n1831;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4234 = n1831;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4234 = n3282;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4234 = n3221;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4234 = n1831;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4234 = n1831;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4234 = n1831;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4234 = n1831;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4234 = n1831;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4234 = n1831;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4234 = n1831;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4234 = n1831;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4234 = n1831;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4234 = n1831;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4234 = n1831;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4234 = n1831;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4234 = n1831;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4234 = n1831;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4234 = n1831;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4234 = n2777;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4234 = n1831;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4234 = n1831;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4234 = n1831;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4234 = n1831;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4234 = n1831;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4234 = n1831;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4234 = n1831;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4234 = n1831;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4234 = n1831;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4234 = n1831;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4234 = n1831;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4234 = n1831;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4234 = n1831;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4234 = n1831;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4234 = n1831;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4234 = n1831;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4234 = n1831;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4234 = n1831;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4234 = n1831;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4234 = n1831;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4234 = n1831;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4234 = n2254;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4234 = n1831;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4234 = n1831;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4234 = n1831;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4234 = n1831;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4234 = n1831;
      default: n4234 = n1831;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4236 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4236 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4236 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4236 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4236 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4236 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4236 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4236 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4236 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4236 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4236 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4236 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4236 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4236 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4236 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4236 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4236 = n3574;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4236 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4236 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4236 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4236 = n3377;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4236 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4236 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4236 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4236 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4236 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4236 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4236 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4236 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4236 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4236 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4236 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4236 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4236 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4236 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4236 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4236 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4236 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4236 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4236 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4236 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4236 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4236 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4236 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4236 = n2589;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4236 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4236 = n2567;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4236 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4236 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4236 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4236 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4236 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4236 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4236 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4236 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4236 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4236 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4236 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4236 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4236 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4236 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4236 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4236 = n2138;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4236 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4236 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4236 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4236 = 1'b0;
      default: n4236 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4239 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4239 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4239 = n3913;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4239 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4239 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4239 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4239 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4239 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4239 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4239 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4239 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4239 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4239 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4239 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4239 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4239 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4239 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4239 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4239 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4239 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4239 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4239 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4239 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4239 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4239 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4239 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4239 = n3127;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4239 = n3093;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4239 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4239 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4239 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4239 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4239 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4239 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4239 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4239 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4239 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4239 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4239 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4239 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4239 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4239 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4239 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4239 = n2650;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4239 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4239 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4239 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4239 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4239 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4239 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4239 = n2514;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4239 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4239 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4239 = n2420;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4239 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4239 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4239 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4239 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4239 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4239 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4239 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4239 = n2256;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4239 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4239 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4239 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4239 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4239 = 1'b0;
      default: n4239 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4242 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4242 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4242 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4242 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4242 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4242 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4242 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4242 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4242 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4242 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4242 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4242 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4242 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4242 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4242 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4242 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4242 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4242 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4242 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4242 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4242 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4242 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4242 = n3283;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4242 = n3222;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4242 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4242 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4242 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4242 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4242 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4242 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4242 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4242 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4242 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4242 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4242 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4242 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4242 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4242 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4242 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4242 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4242 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4242 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4242 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4242 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4242 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4242 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4242 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4242 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4242 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4242 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4242 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4242 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4242 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4242 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4242 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4242 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4242 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4242 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4242 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4242 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4242 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4242 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4242 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4242 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4242 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4242 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4242 = 1'b0;
      default: n4242 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4245 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4245 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4245 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4245 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4245 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4245 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4245 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4245 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4245 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4245 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4245 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4245 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4245 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4245 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4245 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4245 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4245 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4245 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4245 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4245 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4245 = n3380;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4245 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4245 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4245 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4245 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4245 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4245 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4245 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4245 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4245 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4245 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4245 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4245 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4245 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4245 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4245 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4245 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4245 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4245 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4245 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4245 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4245 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4245 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4245 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4245 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4245 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4245 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4245 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4245 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4245 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4245 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4245 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4245 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4245 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4245 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4245 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4245 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4245 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4245 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4245 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4245 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4245 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4245 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4245 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4245 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4245 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4245 = 1'b0;
      default: n4245 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4248 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4248 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4248 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4248 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4248 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4248 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4248 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4248 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4248 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4248 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4248 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4248 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4248 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4248 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4248 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4248 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4248 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4248 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4248 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4248 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4248 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4248 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4248 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4248 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4248 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4248 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4248 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4248 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4248 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4248 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4248 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4248 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4248 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4248 = n2949;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4248 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4248 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4248 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4248 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4248 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4248 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4248 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4248 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4248 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4248 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4248 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4248 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4248 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4248 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4248 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4248 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4248 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4248 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4248 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4248 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4248 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4248 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4248 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4248 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4248 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4248 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4248 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4248 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4248 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4248 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4248 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4248 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4248 = 1'b0;
      default: n4248 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4251 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4251 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4251 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4251 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4251 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4251 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4251 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4251 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4251 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4251 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4251 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4251 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4251 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4251 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4251 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4251 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4251 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4251 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4251 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4251 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4251 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4251 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4251 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4251 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4251 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4251 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4251 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4251 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4251 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4251 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4251 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4251 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4251 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4251 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4251 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4251 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4251 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4251 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4251 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4251 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4251 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4251 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4251 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4251 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4251 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4251 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4251 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4251 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4251 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4251 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4251 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4251 = n2448;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4251 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4251 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4251 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4251 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4251 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4251 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4251 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4251 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4251 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4251 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4251 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4251 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4251 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4251 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4251 = 1'b0;
      default: n4251 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4254 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4254 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4254 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4254 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4254 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4254 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4254 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4254 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4254 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4254 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4254 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4254 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4254 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4254 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4254 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4254 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4254 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4254 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4254 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4254 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4254 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4254 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4254 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4254 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4254 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4254 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4254 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4254 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4254 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4254 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4254 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4254 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4254 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4254 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4254 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4254 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4254 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4254 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4254 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4254 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4254 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4254 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4254 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4254 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4254 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4254 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4254 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4254 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4254 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4254 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4254 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4254 = n2450;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4254 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4254 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4254 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4254 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4254 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4254 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4254 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4254 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4254 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4254 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4254 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4254 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4254 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4254 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4254 = 1'b0;
      default: n4254 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4257 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4257 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4257 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4257 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4257 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4257 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4257 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4257 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4257 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4257 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4257 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4257 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4257 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4257 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4257 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4257 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4257 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4257 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4257 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4257 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4257 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4257 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4257 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4257 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4257 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4257 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4257 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4257 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4257 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4257 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4257 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4257 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4257 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4257 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4257 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4257 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4257 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4257 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4257 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4257 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4257 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4257 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4257 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4257 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4257 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4257 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4257 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4257 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4257 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4257 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4257 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4257 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4257 = n2433;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4257 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4257 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4257 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4257 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4257 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4257 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4257 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4257 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4257 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4257 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4257 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4257 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4257 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4257 = 1'b0;
      default: n4257 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4260 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4260 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4260 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4260 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4260 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4260 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4260 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4260 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4260 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4260 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4260 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4260 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4260 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4260 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4260 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4260 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4260 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4260 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4260 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4260 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4260 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4260 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4260 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4260 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4260 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4260 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4260 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4260 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4260 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4260 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4260 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4260 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4260 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4260 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4260 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4260 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4260 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4260 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4260 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4260 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4260 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4260 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4260 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4260 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4260 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4260 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4260 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4260 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4260 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4260 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4260 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4260 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4260 = n2435;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4260 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4260 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4260 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4260 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4260 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4260 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4260 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4260 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4260 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4260 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4260 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4260 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4260 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4260 = 1'b0;
      default: n4260 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4263 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4263 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4263 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4263 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4263 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4263 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4263 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4263 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4263 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4263 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4263 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4263 = n3722;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4263 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4263 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4263 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4263 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4263 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4263 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4263 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4263 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4263 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4263 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4263 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4263 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4263 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4263 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4263 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4263 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4263 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4263 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4263 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4263 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4263 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4263 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4263 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4263 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4263 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4263 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4263 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4263 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4263 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4263 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4263 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4263 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4263 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4263 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4263 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4263 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4263 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4263 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4263 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4263 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4263 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4263 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4263 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4263 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4263 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4263 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4263 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4263 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4263 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4263 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4263 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4263 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4263 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4263 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4263 = 1'b0;
      default: n4263 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:659:5 */
  always @*
    case (n3996)
      67'b1000000000000000000000000000000000000000000000000000000000000000000: n4266 = 1'b0;
      67'b0100000000000000000000000000000000000000000000000000000000000000000: n4266 = 1'b0;
      67'b0010000000000000000000000000000000000000000000000000000000000000000: n4266 = 1'b0;
      67'b0001000000000000000000000000000000000000000000000000000000000000000: n4266 = 1'b0;
      67'b0000100000000000000000000000000000000000000000000000000000000000000: n4266 = 1'b0;
      67'b0000010000000000000000000000000000000000000000000000000000000000000: n4266 = 1'b0;
      67'b0000001000000000000000000000000000000000000000000000000000000000000: n4266 = 1'b0;
      67'b0000000100000000000000000000000000000000000000000000000000000000000: n4266 = 1'b0;
      67'b0000000010000000000000000000000000000000000000000000000000000000000: n4266 = 1'b0;
      67'b0000000001000000000000000000000000000000000000000000000000000000000: n4266 = 1'b0;
      67'b0000000000100000000000000000000000000000000000000000000000000000000: n4266 = 1'b0;
      67'b0000000000010000000000000000000000000000000000000000000000000000000: n4266 = 1'b0;
      67'b0000000000001000000000000000000000000000000000000000000000000000000: n4266 = 1'b0;
      67'b0000000000000100000000000000000000000000000000000000000000000000000: n4266 = 1'b0;
      67'b0000000000000010000000000000000000000000000000000000000000000000000: n4266 = 1'b0;
      67'b0000000000000001000000000000000000000000000000000000000000000000000: n4266 = 1'b0;
      67'b0000000000000000100000000000000000000000000000000000000000000000000: n4266 = 1'b0;
      67'b0000000000000000010000000000000000000000000000000000000000000000000: n4266 = 1'b0;
      67'b0000000000000000001000000000000000000000000000000000000000000000000: n4266 = 1'b0;
      67'b0000000000000000000100000000000000000000000000000000000000000000000: n4266 = 1'b0;
      67'b0000000000000000000010000000000000000000000000000000000000000000000: n4266 = 1'b0;
      67'b0000000000000000000001000000000000000000000000000000000000000000000: n4266 = 1'b0;
      67'b0000000000000000000000100000000000000000000000000000000000000000000: n4266 = 1'b0;
      67'b0000000000000000000000010000000000000000000000000000000000000000000: n4266 = 1'b0;
      67'b0000000000000000000000001000000000000000000000000000000000000000000: n4266 = 1'b0;
      67'b0000000000000000000000000100000000000000000000000000000000000000000: n4266 = 1'b0;
      67'b0000000000000000000000000010000000000000000000000000000000000000000: n4266 = 1'b0;
      67'b0000000000000000000000000001000000000000000000000000000000000000000: n4266 = 1'b0;
      67'b0000000000000000000000000000100000000000000000000000000000000000000: n4266 = 1'b0;
      67'b0000000000000000000000000000010000000000000000000000000000000000000: n4266 = 1'b0;
      67'b0000000000000000000000000000001000000000000000000000000000000000000: n4266 = 1'b0;
      67'b0000000000000000000000000000000100000000000000000000000000000000000: n4266 = 1'b0;
      67'b0000000000000000000000000000000010000000000000000000000000000000000: n4266 = 1'b0;
      67'b0000000000000000000000000000000001000000000000000000000000000000000: n4266 = 1'b0;
      67'b0000000000000000000000000000000000100000000000000000000000000000000: n4266 = 1'b0;
      67'b0000000000000000000000000000000000010000000000000000000000000000000: n4266 = 1'b0;
      67'b0000000000000000000000000000000000001000000000000000000000000000000: n4266 = 1'b0;
      67'b0000000000000000000000000000000000000100000000000000000000000000000: n4266 = 1'b0;
      67'b0000000000000000000000000000000000000010000000000000000000000000000: n4266 = 1'b0;
      67'b0000000000000000000000000000000000000001000000000000000000000000000: n4266 = 1'b0;
      67'b0000000000000000000000000000000000000000100000000000000000000000000: n4266 = 1'b0;
      67'b0000000000000000000000000000000000000000010000000000000000000000000: n4266 = 1'b0;
      67'b0000000000000000000000000000000000000000001000000000000000000000000: n4266 = 1'b0;
      67'b0000000000000000000000000000000000000000000100000000000000000000000: n4266 = 1'b0;
      67'b0000000000000000000000000000000000000000000010000000000000000000000: n4266 = 1'b0;
      67'b0000000000000000000000000000000000000000000001000000000000000000000: n4266 = 1'b0;
      67'b0000000000000000000000000000000000000000000000100000000000000000000: n4266 = 1'b0;
      67'b0000000000000000000000000000000000000000000000010000000000000000000: n4266 = 1'b0;
      67'b0000000000000000000000000000000000000000000000001000000000000000000: n4266 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000100000000000000000: n4266 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000010000000000000000: n4266 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000001000000000000000: n4266 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000100000000000000: n4266 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000010000000000000: n4266 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000001000000000000: n4266 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000100000000000: n4266 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000010000000000: n4266 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000001000000000: n4266 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000100000000: n4266 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000010000000: n4266 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000001000000: n4266 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000100000: n4266 = n2258;
      67'b0000000000000000000000000000000000000000000000000000000000000010000: n4266 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000001000: n4266 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000100: n4266 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000010: n4266 = 1'b0;
      67'b0000000000000000000000000000000000000000000000000000000000000000001: n4266 = 1'b0;
      default: n4266 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:2087:14 */
  assign n4270 = ~res_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:2102:7 */
  assign n4273 = bus_clear_f1_i ? 1'b0 : f1_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:2100:7 */
  assign n4275 = bus_set_f1_i ? 1'b1 : n4273;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:2111:28 */
  assign n4277 = clk_mstate_i == 3'b100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:2111:9 */
  assign n4279 = n4277 ? 1'b0 : branch_taken_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:2109:9 */
  assign n4281 = branch_taken_s ? 1'b1 : n4279;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:2120:27 */
  assign n4282 = ~f1_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:2119:9 */
  assign n4283 = cpl_f1_s ? n4282 : n4275;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:2117:9 */
  assign n4285 = clear_f1_s ? 1'b0 : n4283;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:2126:9 */
  assign n4287 = set_mb_s ? 1'b1 : mb_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:2124:9 */
  assign n4289 = clear_mb_s ? 1'b0 : n4287;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:2106:7 */
  assign n4293 = en_clk_i ? n4285 : n4275;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:2106:7 */
  assign n4295 = ent0_clk_s & en_clk_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:2182:27 */
  assign n4309 = read_dec_s ? data_s : 8'b11111111;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:2184:48 */
  assign n4311 = en_clk_i & dm_write_dmem_s;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:2185:48 */
  assign n4312 = pm_inc_pc_s | add_inc_pc_s;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:2186:48 */
  assign n4313 = pm_write_pmem_addr_s | add_write_pmem_addr_s;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:2188:48 */
  assign n4314 = bus_read_bus_s | add_read_bus_s;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:133:5 */
  assign n4315 = {n4126, n4125};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:324:5 */
  assign n4316 = en_clk_i ? n1672 : opc_opcode_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:324:5 */
  always @(posedge clk_i or posedge n1666)
    if (n1666)
      n4317 <= 8'b00000000;
    else
      n4317 <= n4316;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:2098:5 */
  assign n4318 = en_clk_i ? n4281 : branch_taken_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:2098:5 */
  always @(posedge clk_i or posedge n4270)
    if (n4270)
      n4319 <= 1'b0;
    else
      n4319 <= n4318;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:2098:5 */
  always @(posedge clk_i or posedge n4270)
    if (n4270)
      n4320 <= 1'b0;
    else
      n4320 <= n4293;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:2098:5 */
  assign n4321 = en_clk_i ? n4289 : mb_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:2098:5 */
  always @(posedge clk_i or posedge n4270)
    if (n4270)
      n4322 <= 1'b0;
    else
      n4322 <= n4321;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:2098:5 */
  assign n4323 = n4295 ? 1'b1 : t0_dir_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:2098:5 */
  always @(posedge clk_i or posedge n4270)
    if (n4270)
      n4324 <= 1'b0;
    else
      n4324 <= n4323;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:324:5 */
  assign n4325 = en_clk_i ? n1673 : mnemonic_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\decoder.vhd:324:5 */
  always @(posedge clk_i or posedge n1666)
    if (n1666)
      n4326 <= 7'b0101001;
    else
      n4326 <= n4325;
endmodule

module t48_db_bus_Brtl
  (input  clk_i,
   input  res_i,
   input  en_clk_i,
   input  ea_i,
   input  [7:0] data_i,
   output [7:0] data_o,
   input  write_bus_i,
   input  read_bus_i,
   input  output_pcl_i,
   input  bidir_bus_i,
   input  [7:0] pcl_i,
   input  [7:0] db_i,
   output [7:0] db_o,
   output db_dir_o);
  wire [7:0] bus_q;
  wire db_dir_q;
  wire db_dir_qq;
  wire n771;
  wire n774;
  wire n775;
  wire n777;
  wire n780;
  wire n781;
  wire [7:0] n794;
  wire n802;
  wire n803;
  wire n805;
  wire [7:0] n806;
  wire [7:0] n807;
  reg [7:0] n808;
  wire n809;
  reg n810;
  wire n811;
  reg n812;
  assign data_o = n806; //(module output)
  assign db_o = n794; //(module output)
  assign db_dir_o = n803; //(module output)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\db_bus.vhd:80:10 */
  assign bus_q = n808; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\db_bus.vhd:83:10 */
  assign db_dir_q = n810; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\db_bus.vhd:84:10 */
  assign db_dir_qq = n812; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\db_bus.vhd:96:14 */
  assign n771 = ~res_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\db_bus.vhd:103:9 */
  assign n774 = write_bus_i ? 1'b1 : db_dir_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\db_bus.vhd:115:26 */
  assign n775 = ea_i | bidir_bus_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\db_bus.vhd:115:9 */
  assign n777 = n775 ? 1'b0 : db_dir_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\db_bus.vhd:110:9 */
  assign n780 = write_bus_i ? 1'b1 : n777;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\db_bus.vhd:102:7 */
  assign n781 = write_bus_i & en_clk_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\db_bus.vhd:133:15 */
  assign n794 = output_pcl_i ? pcl_i : bus_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\t48_pack-p.vhd:64:5 */
  assign n802 = output_pcl_i ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\db_bus.vhd:135:25 */
  assign n803 = db_dir_qq | n802;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\db_bus.vhd:138:20 */
  assign n805 = ~read_bus_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\db_bus.vhd:138:15 */
  assign n806 = n805 ? 8'b11111111 : db_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\db_bus.vhd:101:5 */
  assign n807 = n781 ? data_i : bus_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\db_bus.vhd:101:5 */
  always @(posedge clk_i or posedge n771)
    if (n771)
      n808 <= 8'b00000000;
    else
      n808 <= n807;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\db_bus.vhd:101:5 */
  assign n809 = en_clk_i ? n780 : db_dir_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\db_bus.vhd:101:5 */
  always @(posedge clk_i or posedge n771)
    if (n771)
      n810 <= 1'b0;
    else
      n810 <= n809;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\db_bus.vhd:101:5 */
  assign n811 = en_clk_i ? n774 : db_dir_qq;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\db_bus.vhd:101:5 */
  always @(posedge clk_i or posedge n771)
    if (n771)
      n812 <= 1'b0;
    else
      n812 <= n811;
endmodule

module t48_cond_branch_Brtl
  (input  clk_i,
   input  res_i,
   input  en_clk_i,
   input  compute_take_i,
   input  [3:0] branch_cond_i,
   output take_branch_o,
   input  [7:0] accu_i,
   input  t0_i,
   input  t1_i,
   input  int_n_i,
   input  f0_i,
   input  f1_i,
   input  tf_i,
   input  carry_i,
   input  ibf_i,
   input  obf_i,
   input  [2:0] comp_value_i);
  wire take_branch_s;
  wire take_branch_q;
  wire n696;
  wire n698;
  wire n699;
  wire n701;
  wire n702;
  wire n703;
  wire n704;
  wire n705;
  wire n706;
  wire n707;
  wire n708;
  wire n709;
  wire n710;
  wire n711;
  wire n712;
  wire n713;
  wire n714;
  wire n715;
  wire n716;
  wire n717;
  wire n718;
  wire n720;
  wire n721;
  wire n722;
  wire n724;
  wire n726;
  wire n728;
  wire n729;
  wire n731;
  wire n732;
  wire n733;
  wire n735;
  wire n736;
  wire n737;
  wire n739;
  wire n741;
  wire n742;
  wire n744;
  wire n746;
  wire [10:0] n747;
  reg n749;
  wire n756;
  wire n759;
  wire n764;
  reg n765;
  wire n766;
  assign take_branch_o = take_branch_q; //(module output)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\cond_branch.vhd:85:10 */
  assign take_branch_s = n749; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\cond_branch.vhd:86:10 */
  assign take_branch_q = n765; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\cond_branch.vhd:114:9 */
  assign n696 = n766 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\cond_branch.vhd:113:7 */
  assign n698 = branch_cond_i == 4'b0000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\cond_branch.vhd:121:33 */
  assign n699 = accu_i[7]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\cond_branch.vhd:121:24 */
  assign n701 = 1'b0 | n699;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\cond_branch.vhd:121:33 */
  assign n702 = accu_i[6]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\cond_branch.vhd:121:24 */
  assign n703 = n701 | n702;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\cond_branch.vhd:121:33 */
  assign n704 = accu_i[5]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\cond_branch.vhd:121:24 */
  assign n705 = n703 | n704;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\cond_branch.vhd:121:33 */
  assign n706 = accu_i[4]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\cond_branch.vhd:121:24 */
  assign n707 = n705 | n706;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\cond_branch.vhd:121:33 */
  assign n708 = accu_i[3]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\cond_branch.vhd:121:24 */
  assign n709 = n707 | n708;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\cond_branch.vhd:121:33 */
  assign n710 = accu_i[2]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\cond_branch.vhd:121:24 */
  assign n711 = n709 | n710;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\cond_branch.vhd:121:33 */
  assign n712 = accu_i[1]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\cond_branch.vhd:121:24 */
  assign n713 = n711 | n712;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\cond_branch.vhd:121:33 */
  assign n714 = accu_i[0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\cond_branch.vhd:121:24 */
  assign n715 = n713 | n714;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\cond_branch.vhd:123:49 */
  assign n716 = comp_value_i[0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\cond_branch.vhd:123:33 */
  assign n717 = ~n716;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\cond_branch.vhd:123:31 */
  assign n718 = n715 == n717;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\cond_branch.vhd:119:7 */
  assign n720 = branch_cond_i == 4'b0001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\cond_branch.vhd:127:48 */
  assign n721 = comp_value_i[0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\cond_branch.vhd:127:34 */
  assign n722 = carry_i == n721;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\cond_branch.vhd:126:7 */
  assign n724 = branch_cond_i == 4'b0010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\cond_branch.vhd:130:7 */
  assign n726 = branch_cond_i == 4'b0011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\cond_branch.vhd:134:7 */
  assign n728 = branch_cond_i == 4'b0100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\cond_branch.vhd:139:34 */
  assign n729 = ~int_n_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\cond_branch.vhd:138:7 */
  assign n731 = branch_cond_i == 4'b0101;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\cond_branch.vhd:143:45 */
  assign n732 = comp_value_i[0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\cond_branch.vhd:143:31 */
  assign n733 = t0_i == n732;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\cond_branch.vhd:142:7 */
  assign n735 = branch_cond_i == 4'b0110;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\cond_branch.vhd:147:45 */
  assign n736 = comp_value_i[0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\cond_branch.vhd:147:31 */
  assign n737 = t1_i == n736;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\cond_branch.vhd:146:7 */
  assign n739 = branch_cond_i == 4'b0111;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\cond_branch.vhd:150:7 */
  assign n741 = branch_cond_i == 4'b1000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\cond_branch.vhd:155:32 */
  assign n742 = ~ibf_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\cond_branch.vhd:154:7 */
  assign n744 = branch_cond_i == 4'b1001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\cond_branch.vhd:158:7 */
  assign n746 = branch_cond_i == 4'b1010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\cond_branch.vhd:111:5 */
  assign n747 = {n746, n744, n741, n739, n735, n731, n728, n726, n724, n720, n698};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\cond_branch.vhd:111:5 */
  always @*
    case (n747)
      11'b10000000000: n749 = obf_i;
      11'b01000000000: n749 = n742;
      11'b00100000000: n749 = tf_i;
      11'b00010000000: n749 = n737;
      11'b00001000000: n749 = n733;
      11'b00000100000: n749 = n729;
      11'b00000010000: n749 = f1_i;
      11'b00000001000: n749 = f0_i;
      11'b00000000100: n749 = n722;
      11'b00000000010: n749 = n718;
      11'b00000000001: n749 = n696;
      default: n749 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\cond_branch.vhd:183:14 */
  assign n756 = ~res_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\cond_branch.vhd:187:7 */
  assign n759 = compute_take_i & en_clk_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\cond_branch.vhd:186:5 */
  assign n764 = n759 ? take_branch_s : take_branch_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\cond_branch.vhd:186:5 */
  always @(posedge clk_i or posedge n756)
    if (n756)
      n765 <= 1'b0;
    else
      n765 <= n764;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\cond_branch.vhd:114:19 */
  assign n766 = accu_i[comp_value_i * 1 +: 1]; //(Bmux)
endmodule

module t48_clock_ctrl_Brtl_1
  (input  clk_i,
   input  xtal_i,
   input  xtal_en_i,
   input  res_i,
   input  en_clk_i,
   output xtal3_o,
   output t0_o,
   input  multi_cycle_i,
   input  assert_psen_i,
   input  assert_prog_i,
   input  assert_rd_i,
   input  assert_wr_i,
   output [2:0] mstate_o,
   output second_cycle_o,
   output ale_o,
   output psen_o,
   output prog_o,
   output rd_o,
   output wr_o);
  wire [1:0] xtal_q;
  wire xtal2_s;
  wire xtal3_s;
  wire x2_s;
  wire x3_s;
  wire t0_q;
  wire [2:0] mstate_q;
  wire ale_q;
  wire psen_q;
  wire prog_q;
  wire rd_q;
  wire wr_q;
  wire second_cycle_q;
  wire multi_cycle_q;
  wire n480;
  wire n483;
  wire [1:0] n485;
  wire [1:0] n487;
  wire n490;
  wire n508;
  wire n509;
  wire n510;
  wire n514;
  wire n515;
  wire n516;
  wire n533;
  wire n541;
  wire n543;
  wire n545;
  wire n546;
  wire n548;
  wire n550;
  wire n551;
  wire n552;
  wire n554;
  wire n556;
  wire n558;
  wire n560;
  wire n562;
  wire n564;
  wire n566;
  wire n568;
  wire n570;
  wire n572;
  wire n573;
  wire n574;
  wire n575;
  wire n576;
  wire n577;
  wire n579;
  wire n581;
  wire n583;
  wire [4:0] n584;
  reg n586;
  reg n588;
  reg n590;
  reg n592;
  reg n594;
  wire n612;
  wire n615;
  wire n617;
  wire n619;
  wire n621;
  wire n623;
  wire [4:0] n624;
  reg [2:0] n631;
  wire n640;
  wire n643;
  wire n645;
  wire n646;
  wire n648;
  wire n649;
  wire n651;
  wire n652;
  wire n653;
  wire n655;
  wire n657;
  wire [1:0] n673;
  reg [1:0] n674;
  wire n675;
  reg n676;
  wire [2:0] n677;
  reg [2:0] n678;
  reg n679;
  reg n680;
  reg n681;
  reg n682;
  reg n683;
  wire n684;
  reg n685;
  wire n686;
  reg n687;
  assign xtal3_o = xtal3_s; //(module output)
  assign t0_o = t0_q; //(module output)
  assign mstate_o = mstate_q; //(module output)
  assign second_cycle_o = second_cycle_q; //(module output)
  assign ale_o = ale_q; //(module output)
  assign psen_o = psen_q; //(module output)
  assign prog_o = prog_q; //(module output)
  assign rd_o = rd_q; //(module output)
  assign wr_o = wr_q; //(module output)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:85:10 */
  assign xtal_q = n674; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:87:10 */
  assign xtal2_s = n533; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:88:10 */
  assign xtal3_s = n541; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:90:10 */
  assign x2_s = n510; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:91:10 */
  assign x3_s = n516; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:93:10 */
  assign t0_q = n676; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:97:10 */
  assign mstate_q = n678; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:99:10 */
  assign ale_q = n679; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:100:10 */
  assign psen_q = n680; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:101:10 */
  assign prog_q = n681; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:102:10 */
  assign rd_q = n682; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:103:10 */
  assign wr_q = n683; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:107:10 */
  assign second_cycle_q = n685; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:108:10 */
  assign multi_cycle_q = n687; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:132:16 */
  assign n480 = ~res_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:138:21 */
  assign n483 = $unsigned(xtal_q) < $unsigned(2'b10);
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:139:30 */
  assign n485 = xtal_q + 2'b01;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:138:11 */
  assign n487 = n483 ? n485 : 2'b00;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:144:11 */
  assign n490 = xtal3_s ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:159:25 */
  assign n508 = xtal_q == 2'b01;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:159:29 */
  assign n509 = xtal_en_i & n508;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:159:13 */
  assign n510 = n509 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:162:25 */
  assign n514 = xtal_q == 2'b10;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:162:29 */
  assign n515 = xtal_en_i & n514;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:162:13 */
  assign n516 = n515 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\t48_pack-p.vhd:73:5 */
  assign n533 = x2_s ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\t48_pack-p.vhd:73:5 */
  assign n541 = x3_s ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:201:14 */
  assign n543 = ~res_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:213:26 */
  assign n545 = ~second_cycle_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:213:22 */
  assign n546 = n545 & xtal2_s;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:213:11 */
  assign n548 = n551 ? 1'b1 : rd_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:213:11 */
  assign n550 = n552 ? 1'b1 : wr_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:213:11 */
  assign n551 = assert_rd_i & n546;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:213:11 */
  assign n552 = assert_wr_i & n546;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:211:9 */
  assign n554 = mstate_q == 3'b100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:223:11 */
  assign n556 = xtal3_s ? 1'b0 : psen_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:222:9 */
  assign n558 = mstate_q == 3'b000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:228:11 */
  assign n560 = xtal3_s ? 1'b0 : prog_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:228:11 */
  assign n562 = xtal3_s ? 1'b0 : rd_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:228:11 */
  assign n564 = xtal3_s ? 1'b0 : wr_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:227:9 */
  assign n566 = mstate_q == 3'b001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:238:11 */
  assign n568 = xtal3_s ? 1'b1 : ale_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:236:9 */
  assign n570 = mstate_q == 3'b010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:243:11 */
  assign n572 = n573 ? 1'b1 : psen_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:243:11 */
  assign n573 = assert_psen_i & xtal3_s;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:252:22 */
  assign n574 = multi_cycle_q & xtal3_s;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:253:32 */
  assign n575 = ~second_cycle_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:253:28 */
  assign n576 = n575 & n574;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:253:51 */
  assign n577 = assert_prog_i & n576;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:252:11 */
  assign n579 = n577 ? 1'b1 : prog_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:258:11 */
  assign n581 = xtal2_s ? 1'b0 : ale_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:242:9 */
  assign n583 = mstate_q == 3'b011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:210:7 */
  assign n584 = {n583, n570, n566, n558, n554};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:210:7 */
  always @*
    case (n584)
      5'b10000: n586 = n581;
      5'b01000: n586 = n568;
      5'b00100: n586 = ale_q;
      5'b00010: n586 = ale_q;
      5'b00001: n586 = ale_q;
      default: n586 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:210:7 */
  always @*
    case (n584)
      5'b10000: n588 = n572;
      5'b01000: n588 = psen_q;
      5'b00100: n588 = psen_q;
      5'b00010: n588 = n556;
      5'b00001: n588 = psen_q;
      default: n588 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:210:7 */
  always @*
    case (n584)
      5'b10000: n590 = n579;
      5'b01000: n590 = prog_q;
      5'b00100: n590 = n560;
      5'b00010: n590 = prog_q;
      5'b00001: n590 = prog_q;
      default: n590 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:210:7 */
  always @*
    case (n584)
      5'b10000: n592 = rd_q;
      5'b01000: n592 = rd_q;
      5'b00100: n592 = n562;
      5'b00010: n592 = rd_q;
      5'b00001: n592 = n548;
      default: n592 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:210:7 */
  always @*
    case (n584)
      5'b10000: n594 = wr_q;
      5'b01000: n594 = wr_q;
      5'b00100: n594 = n564;
      5'b00010: n594 = wr_q;
      5'b00001: n594 = n550;
      default: n594 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:287:14 */
  assign n612 = ~res_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:298:11 */
  assign n615 = mstate_q == 3'b100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:301:11 */
  assign n617 = mstate_q == 3'b000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:304:11 */
  assign n619 = mstate_q == 3'b001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:307:11 */
  assign n621 = mstate_q == 3'b010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:310:11 */
  assign n623 = mstate_q == 3'b011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:297:9 */
  assign n624 = {n623, n621, n619, n617, n615};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:297:9 */
  always @*
    case (n624)
      5'b10000: n631 = 3'b100;
      5'b01000: n631 = 3'b011;
      5'b00100: n631 = 3'b010;
      5'b00010: n631 = 3'b001;
      5'b00001: n631 = 3'b000;
      default: n631 = 3'b000;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:344:14 */
  assign n640 = ~res_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:351:30 */
  assign n643 = mstate_q == 3'b001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:352:30 */
  assign n645 = mstate_q == 3'b100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:355:21 */
  assign n646 = multi_cycle_i & n643;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:355:9 */
  assign n648 = n646 ? 1'b1 : multi_cycle_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:360:26 */
  assign n649 = n645 & multi_cycle_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:360:9 */
  assign n651 = n649 ? 1'b1 : second_cycle_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:366:27 */
  assign n652 = second_cycle_q & multi_cycle_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:365:21 */
  assign n653 = n652 & n645;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:365:9 */
  assign n655 = n653 ? 1'b0 : n651;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:365:9 */
  assign n657 = n653 ? 1'b0 : n648;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:136:7 */
  assign n673 = xtal_en_i ? n487 : xtal_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:136:7 */
  always @(posedge xtal_i or posedge n480)
    if (n480)
      n674 <= 2'b00;
    else
      n674 <= n673;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:136:7 */
  assign n675 = xtal_en_i ? n490 : t0_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:136:7 */
  always @(posedge xtal_i or posedge n480)
    if (n480)
      n676 <= 1'b0;
    else
      n676 <= n675;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:294:5 */
  assign n677 = en_clk_i ? n631 : mstate_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:294:5 */
  always @(posedge clk_i or posedge n612)
    if (n612)
      n678 <= 3'b010;
    else
      n678 <= n677;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:208:5 */
  always @(posedge xtal_i or posedge n543)
    if (n543)
      n679 <= 1'b0;
    else
      n679 <= n586;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:208:5 */
  always @(posedge xtal_i or posedge n543)
    if (n543)
      n680 <= 1'b0;
    else
      n680 <= n588;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:208:5 */
  always @(posedge xtal_i or posedge n543)
    if (n543)
      n681 <= 1'b0;
    else
      n681 <= n590;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:208:5 */
  always @(posedge xtal_i or posedge n543)
    if (n543)
      n682 <= 1'b0;
    else
      n682 <= n592;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:208:5 */
  always @(posedge xtal_i or posedge n543)
    if (n543)
      n683 <= 1'b0;
    else
      n683 <= n594;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:348:5 */
  assign n684 = en_clk_i ? n655 : second_cycle_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:348:5 */
  always @(posedge clk_i or posedge n640)
    if (n640)
      n685 <= 1'b0;
    else
      n685 <= n684;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:348:5 */
  assign n686 = en_clk_i ? n657 : multi_cycle_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\clock_ctrl.vhd:348:5 */
  always @(posedge clk_i or posedge n640)
    if (n640)
      n687 <= 1'b0;
    else
      n687 <= n686;
endmodule

module t48_bus_mux_Brtl
  (input  [7:0] alu_data_i,
   input  [7:0] bus_data_i,
   input  [7:0] dec_data_i,
   input  [7:0] dm_data_i,
   input  [7:0] pm_data_i,
   input  [7:0] p0_data_i,
   input  [7:0] p1_data_i,
   input  [7:0] p2_data_i,
   input  [7:0] psw_data_i,
   input  [7:0] tim_data_i,
   input  [7:0] adc_data_i,
   output [7:0] data_o);
  wire [7:0] n460;
  wire [7:0] n461;
  wire [7:0] n462;
  wire [7:0] n463;
  wire [7:0] n464;
  wire [7:0] n465;
  wire [7:0] n466;
  wire [7:0] n467;
  wire [7:0] n468;
  wire [7:0] n469;
  assign data_o = n469; //(module output)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\bus_mux.vhd:87:26 */
  assign n460 = alu_data_i & bus_data_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\bus_mux.vhd:88:26 */
  assign n461 = n460 & dec_data_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\bus_mux.vhd:89:26 */
  assign n462 = n461 & dm_data_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\bus_mux.vhd:90:26 */
  assign n463 = n462 & pm_data_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\bus_mux.vhd:91:26 */
  assign n464 = n463 & p0_data_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\bus_mux.vhd:92:26 */
  assign n465 = n464 & p1_data_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\bus_mux.vhd:93:26 */
  assign n466 = n465 & p2_data_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\bus_mux.vhd:94:26 */
  assign n467 = n466 & psw_data_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\bus_mux.vhd:95:26 */
  assign n468 = n467 & tim_data_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\bus_mux.vhd:96:26 */
  assign n469 = n468 & adc_data_i;
endmodule

module t48_alu_Brtl
  (input  clk_i,
   input  res_i,
   input  en_clk_i,
   input  [7:0] data_i,
   output [7:0] data_o,
   input  write_accu_i,
   input  write_shadow_i,
   input  write_temp_reg_i,
   input  read_alu_i,
   input  carry_i,
   output carry_o,
   output aux_carry_o,
   input  [3:0] alu_op_i,
   input  use_carry_i,
   input  da_high_i,
   output da_overflow_o,
   input  accu_low_i,
   input  p06_temp_reg_i,
   input  p60_temp_reg_i);
  wire [7:0] accumulator_q;
  wire [7:0] accu_shadow_q;
  wire [7:0] temp_req_q;
  wire [7:0] in_a_s;
  wire [7:0] in_b_s;
  wire [7:0] data_s;
  wire [8:0] add_result_s;
  wire n209;
  wire [3:0] n211;
  wire [3:0] n212;
  wire [3:0] n213;
  wire [3:0] n214;
  wire [3:0] n215;
  wire [3:0] n216;
  wire [7:0] n217;
  wire [7:0] n219;
  wire [7:0] n220;
  wire [7:0] n222;
  wire [7:0] n224;
  wire n225;
  wire [7:0] n239;
  wire n241;
  wire [7:0] n242;
  wire n244;
  wire [7:0] n245;
  wire n247;
  wire [7:0] n248;
  wire n249;
  wire n251;
  wire [7:0] n252;
  wire n254;
  wire n256;
  wire [6:0] n257;
  wire n258;
  wire n259;
  wire n260;
  wire n262;
  wire [6:0] n263;
  wire n264;
  wire n265;
  wire n266;
  wire n268;
  wire [3:0] n269;
  wire [3:0] n270;
  wire n272;
  wire [7:0] n273;
  wire n275;
  wire [7:0] n276;
  wire n278;
  wire [3:0] n279;
  wire [3:0] n280;
  wire [7:0] n281;
  wire n283;
  wire n285;
  wire [12:0] n286;
  reg n288;
  wire n290;
  wire n291;
  wire n292;
  wire n293;
  wire n294;
  wire n296;
  wire n297;
  wire n298;
  wire n299;
  wire n300;
  wire n301;
  reg n303;
  wire [2:0] n304;
  wire [2:0] n305;
  wire [2:0] n306;
  wire [2:0] n307;
  wire [2:0] n308;
  wire [2:0] n310;
  wire [2:0] n311;
  wire [2:0] n312;
  wire [2:0] n313;
  wire [2:0] n314;
  wire [2:0] n315;
  wire [2:0] n316;
  reg [2:0] n318;
  wire [2:0] n319;
  wire [2:0] n320;
  wire [2:0] n321;
  wire [2:0] n322;
  wire [2:0] n323;
  wire [2:0] n325;
  wire [2:0] n326;
  wire [2:0] n327;
  wire [2:0] n328;
  wire [2:0] n329;
  wire [2:0] n330;
  wire [2:0] n331;
  reg [2:0] n333;
  wire n334;
  wire n335;
  wire n336;
  wire n337;
  wire n338;
  wire n340;
  wire n341;
  wire n342;
  wire n343;
  wire n344;
  wire n345;
  reg n347;
  wire n359;
  wire n362;
  localparam [8:0] n363 = 9'b000000000;
  wire [7:0] n364;
  wire [8:0] n366;
  wire [8:0] n368;
  localparam [8:0] n370 = 9'b000000000;
  wire [7:0] n371;
  wire n373;
  wire n375;
  wire [1:0] n376;
  wire n378;
  reg n379;
  wire [7:0] n381;
  reg [7:0] n382;
  wire [8:0] n384;
  wire [8:0] n385;
  wire [8:0] n386;
  wire [8:0] n387;
  wire n388;
  wire n389;
  wire [1:0] n390;
  wire n391;
  wire n394;
  wire n396;
  wire n398;
  wire n399;
  wire n400;
  wire n401;
  wire n404;
  wire n406;
  wire n408;
  wire n409;
  wire [1:0] n410;
  reg n412;
  wire [3:0] n419;
  wire [3:0] n420;
  wire [3:0] n421;
  wire n429;
  wire n431;
  wire n432;
  wire n434;
  wire n435;
  wire n437;
  wire n438;
  wire n440;
  wire n441;
  wire n443;
  wire n444;
  reg n447;
  wire [7:0] n450;
  wire [7:0] n452;
  wire [7:0] n453;
  reg [7:0] n454;
  wire [7:0] n455;
  reg [7:0] n456;
  wire [7:0] n457;
  reg [7:0] n458;
  assign data_o = n450; //(module output)
  assign carry_o = n288; //(module output)
  assign aux_carry_o = n412; //(module output)
  assign da_overflow_o = n447; //(module output)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:94:10 */
  assign accumulator_q = n454; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:95:10 */
  assign accu_shadow_q = n456; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:96:10 */
  assign temp_req_q = n458; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:98:10 */
  assign in_a_s = accu_shadow_q; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:99:10 */
  assign in_b_s = temp_req_q; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:101:10 */
  assign data_s = n452; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:103:10 */
  assign add_result_s = n387; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:117:14 */
  assign n209 = ~res_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:127:52 */
  assign n211 = data_i[3:0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:48:8 */
  assign n212 = data_i[3:0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:126:11 */
  assign n213 = accu_low_i ? n211 : n212;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:48:8 */
  assign n214 = data_i[7:4]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:94:10 */
  assign n215 = accumulator_q[7:4]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:126:11 */
  assign n216 = accu_low_i ? n215 : n214;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:125:9 */
  assign n217 = {n216, n213};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:133:9 */
  assign n219 = write_shadow_i ? data_i : accumulator_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:147:9 */
  assign n220 = write_temp_reg_i ? data_i : temp_req_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:144:9 */
  assign n222 = p60_temp_reg_i ? 8'b01100000 : n220;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:141:9 */
  assign n224 = p06_temp_reg_i ? 8'b00000110 : n222;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:123:7 */
  assign n225 = write_accu_i & en_clk_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:198:26 */
  assign n239 = in_a_s & in_b_s;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:197:7 */
  assign n241 = alu_op_i == 4'b0000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:202:26 */
  assign n242 = in_a_s | in_b_s;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:201:7 */
  assign n244 = alu_op_i == 4'b0001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:206:26 */
  assign n245 = in_a_s ^ in_b_s;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:205:7 */
  assign n247 = alu_op_i == 4'b0010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:210:32 */
  assign n248 = add_result_s[7:0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:211:32 */
  assign n249 = add_result_s[8]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:209:7 */
  assign n251 = alu_op_i == 4'b1010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:215:19 */
  assign n252 = ~in_a_s;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:214:7 */
  assign n254 = alu_op_i == 4'b0011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:218:7 */
  assign n256 = alu_op_i == 4'b0100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:223:37 */
  assign n257 = in_a_s[6:0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:224:37 */
  assign n258 = in_a_s[7]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:229:37 */
  assign n259 = in_a_s[7]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:226:9 */
  assign n260 = use_carry_i ? carry_i : n259;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:222:7 */
  assign n262 = alu_op_i == 4'b0101;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:234:37 */
  assign n263 = in_a_s[7:1]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:235:37 */
  assign n264 = in_a_s[0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:240:37 */
  assign n265 = in_a_s[0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:237:9 */
  assign n266 = use_carry_i ? carry_i : n265;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:233:7 */
  assign n268 = alu_op_i == 4'b0110;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:245:37 */
  assign n269 = in_a_s[7:4]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:246:37 */
  assign n270 = in_a_s[3:0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:244:7 */
  assign n272 = alu_op_i == 4'b0111;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:250:31 */
  assign n273 = add_result_s[7:0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:249:7 */
  assign n275 = alu_op_i == 4'b1000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:254:31 */
  assign n276 = add_result_s[7:0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:253:7 */
  assign n278 = alu_op_i == 4'b1001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:258:25 */
  assign n279 = in_b_s[7:4]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:258:46 */
  assign n280 = in_a_s[3:0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:258:38 */
  assign n281 = {n279, n280};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:257:7 */
  assign n283 = alu_op_i == 4'b1011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:261:7 */
  assign n285 = alu_op_i == 4'b1100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:195:5 */
  assign n286 = {n285, n283, n278, n275, n272, n268, n262, n256, n254, n251, n247, n244, n241};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:195:5 */
  always @*
    case (n286)
      13'b1000000000000: n288 = 1'b0;
      13'b0100000000000: n288 = 1'b0;
      13'b0010000000000: n288 = 1'b0;
      13'b0001000000000: n288 = 1'b0;
      13'b0000100000000: n288 = 1'b0;
      13'b0000010000000: n288 = n264;
      13'b0000001000000: n288 = n258;
      13'b0000000100000: n288 = 1'b0;
      13'b0000000010000: n288 = 1'b0;
      13'b0000000001000: n288 = n249;
      13'b0000000000100: n288 = 1'b0;
      13'b0000000000010: n288 = 1'b0;
      13'b0000000000001: n288 = 1'b0;
      default: n288 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:198:26 */
  assign n290 = n239[0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:202:26 */
  assign n291 = n242[0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:206:26 */
  assign n292 = n245[0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:210:32 */
  assign n293 = n248[0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:215:19 */
  assign n294 = n252[0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:234:37 */
  assign n296 = n263[0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:245:37 */
  assign n297 = n269[0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:250:31 */
  assign n298 = n273[0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:254:31 */
  assign n299 = n276[0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:258:38 */
  assign n300 = n281[0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:98:10 */
  assign n301 = in_a_s[0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:195:5 */
  always @*
    case (n286)
      13'b1000000000000: n303 = n301;
      13'b0100000000000: n303 = n300;
      13'b0010000000000: n303 = n299;
      13'b0001000000000: n303 = n298;
      13'b0000100000000: n303 = n297;
      13'b0000010000000: n303 = n296;
      13'b0000001000000: n303 = n260;
      13'b0000000100000: n303 = 1'b0;
      13'b0000000010000: n303 = n294;
      13'b0000000001000: n303 = n293;
      13'b0000000000100: n303 = n292;
      13'b0000000000010: n303 = n291;
      13'b0000000000001: n303 = n290;
      default: n303 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:198:26 */
  assign n304 = n239[3:1]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:202:26 */
  assign n305 = n242[3:1]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:206:26 */
  assign n306 = n245[3:1]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:210:32 */
  assign n307 = n248[3:1]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:215:19 */
  assign n308 = n252[3:1]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:223:37 */
  assign n310 = n257[2:0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:234:37 */
  assign n311 = n263[3:1]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:245:37 */
  assign n312 = n269[3:1]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:250:31 */
  assign n313 = n273[3:1]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:254:31 */
  assign n314 = n276[3:1]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:258:38 */
  assign n315 = n281[3:1]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:98:10 */
  assign n316 = in_a_s[3:1]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:195:5 */
  always @*
    case (n286)
      13'b1000000000000: n318 = n316;
      13'b0100000000000: n318 = n315;
      13'b0010000000000: n318 = n314;
      13'b0001000000000: n318 = n313;
      13'b0000100000000: n318 = n312;
      13'b0000010000000: n318 = n311;
      13'b0000001000000: n318 = n310;
      13'b0000000100000: n318 = 3'b000;
      13'b0000000010000: n318 = n308;
      13'b0000000001000: n318 = n307;
      13'b0000000000100: n318 = n306;
      13'b0000000000010: n318 = n305;
      13'b0000000000001: n318 = n304;
      default: n318 = 3'b000;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:198:26 */
  assign n319 = n239[6:4]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:202:26 */
  assign n320 = n242[6:4]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:206:26 */
  assign n321 = n245[6:4]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:210:32 */
  assign n322 = n248[6:4]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:215:19 */
  assign n323 = n252[6:4]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:223:37 */
  assign n325 = n257[5:3]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:234:37 */
  assign n326 = n263[6:4]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:246:37 */
  assign n327 = n270[2:0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:250:31 */
  assign n328 = n273[6:4]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:254:31 */
  assign n329 = n276[6:4]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:258:38 */
  assign n330 = n281[6:4]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:98:10 */
  assign n331 = in_a_s[6:4]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:195:5 */
  always @*
    case (n286)
      13'b1000000000000: n333 = n331;
      13'b0100000000000: n333 = n330;
      13'b0010000000000: n333 = n329;
      13'b0001000000000: n333 = n328;
      13'b0000100000000: n333 = n327;
      13'b0000010000000: n333 = n326;
      13'b0000001000000: n333 = n325;
      13'b0000000100000: n333 = 3'b000;
      13'b0000000010000: n333 = n323;
      13'b0000000001000: n333 = n322;
      13'b0000000000100: n333 = n321;
      13'b0000000000010: n333 = n320;
      13'b0000000000001: n333 = n319;
      default: n333 = 3'b000;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:198:26 */
  assign n334 = n239[7]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:202:26 */
  assign n335 = n242[7]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:206:26 */
  assign n336 = n245[7]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:210:32 */
  assign n337 = n248[7]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:215:19 */
  assign n338 = n252[7]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:223:37 */
  assign n340 = n257[6]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:246:37 */
  assign n341 = n270[3]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:250:31 */
  assign n342 = n273[7]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:254:31 */
  assign n343 = n276[7]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:258:38 */
  assign n344 = n281[7]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:98:10 */
  assign n345 = in_a_s[7]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:195:5 */
  always @*
    case (n286)
      13'b1000000000000: n347 = n345;
      13'b0100000000000: n347 = n344;
      13'b0010000000000: n347 = n343;
      13'b0001000000000: n347 = n342;
      13'b0000100000000: n347 = n341;
      13'b0000010000000: n347 = n266;
      13'b0000001000000: n347 = n340;
      13'b0000000100000: n347 = 1'b0;
      13'b0000000010000: n347 = n338;
      13'b0000000001000: n347 = n337;
      13'b0000000000100: n347 = n336;
      13'b0000000000010: n347 = n335;
      13'b0000000000001: n347 = n334;
      default: n347 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:302:20 */
  assign n359 = carry_i & use_carry_i;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:302:5 */
  assign n362 = n359 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:295:14 */
  assign n364 = n363[8:1]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:308:20 */
  assign n366 = {1'b0, in_a_s};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:309:20 */
  assign n368 = {1'b0, in_b_s};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:294:23 */
  assign n371 = n370[8:1]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:312:7 */
  assign n373 = alu_op_i == 4'b1001;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:315:7 */
  assign n375 = alu_op_i == 4'b1000;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:311:5 */
  assign n376 = {n375, n373};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:294:23 */
  assign n378 = n368[0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:311:5 */
  always @*
    case (n376)
      2'b10: n379 = 1'b1;
      2'b01: n379 = 1'b1;
      default: n379 = n378;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:294:23 */
  assign n381 = n368[8:1]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:311:5 */
  always @*
    case (n376)
      2'b10: n382 = 8'b11111111;
      2'b01: n382 = n371;
      default: n382 = n381;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:294:23 */
  assign n384 = {n382, n379};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:322:35 */
  assign n385 = n366 + n384;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:295:14 */
  assign n386 = {n364, n362};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:323:35 */
  assign n387 = n385 + n386;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:329:32 */
  assign n388 = in_a_s[4]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:329:44 */
  assign n389 = in_b_s[4]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:329:36 */
  assign n390 = {n388, n389};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:334:20 */
  assign n391 = n387[4]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:334:9 */
  assign n394 = n391 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:333:7 */
  assign n396 = n390 == 2'b00;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:333:17 */
  assign n398 = n390 == 2'b11;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:333:17 */
  assign n399 = n396 | n398;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:339:20 */
  assign n400 = n387[4]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:339:24 */
  assign n401 = ~n400;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:339:9 */
  assign n404 = n401 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:338:7 */
  assign n406 = n390 == 2'b01;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:338:17 */
  assign n408 = n390 == 2'b10;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:338:17 */
  assign n409 = n406 | n408;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:332:5 */
  assign n410 = {n409, n399};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:332:5 */
  always @*
    case (n410)
      2'b10: n412 = n404;
      2'b01: n412 = n394;
      default: n412 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:384:35 */
  assign n419 = accu_shadow_q[7:4]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:386:35 */
  assign n420 = accu_shadow_q[3:0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:383:5 */
  assign n421 = da_high_i ? n419 : n420;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:368:9 */
  assign n429 = n421 == 4'b1010;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:368:21 */
  assign n431 = n421 == 4'b1011;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:368:21 */
  assign n432 = n429 | n431;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:369:21 */
  assign n434 = n421 == 4'b1100;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:369:21 */
  assign n435 = n432 | n434;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:370:21 */
  assign n437 = n421 == 4'b1101;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:370:21 */
  assign n438 = n435 | n437;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:371:21 */
  assign n440 = n421 == 4'b1110;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:371:21 */
  assign n441 = n438 | n440;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:372:21 */
  assign n443 = n421 == 4'b1111;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:372:21 */
  assign n444 = n441 | n443;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:367:7 */
  always @*
    case (n444)
      1'b1: n447 = 1'b1;
      default: n447 = 1'b0;
    endcase
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:407:13 */
  assign n450 = read_alu_i ? data_s : 8'b11111111;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:101:10 */
  assign n452 = {n347, n333, n318, n303};
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:122:5 */
  assign n453 = n225 ? n217 : accumulator_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:122:5 */
  always @(posedge clk_i or posedge n209)
    if (n209)
      n454 <= 8'b00000000;
    else
      n454 <= n453;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:122:5 */
  assign n455 = en_clk_i ? n219 : accu_shadow_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:122:5 */
  always @(posedge clk_i or posedge n209)
    if (n209)
      n456 <= 8'b00000000;
    else
      n456 <= n455;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:122:5 */
  assign n457 = en_clk_i ? n224 : temp_req_q;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\alu.vhd:122:5 */
  always @(posedge clk_i or posedge n209)
    if (n209)
      n458 <= 8'b00000000;
    else
      n458 <= n457;
endmodule

module t48_core
  (input  xtal_i,
   input  xtal_en_i,
   input  reset_i,
   input  t0_i,
   output t0_o,
   output t0_dir_o,
   input  int_n_i,
   input  ea_i,
   output rd_n_o,
   output psen_n_o,
   output wr_n_o,
   output ale_o,
   input  [7:0] db_i,
   output [7:0] db_o,
   output db_dir_o,
   input  t1_i,
   input  [7:0] p2_i,
   output [7:0] p2_o,
   output p2l_low_imp_o,
   output p2h_low_imp_o,
   input  [7:0] p1_i,
   output [7:0] p1_o,
   output p1_low_imp_o,
   output prog_n_o,
   input  clk_i,
   input  en_clk_i,
   output xtal3_o,
   output [7:0] dmem_addr_o,
   output dmem_we_o,
   input  [7:0] dmem_data_i,
   output [7:0] dmem_data_o,
   output [11:0] pmem_addr_o,
   input  [7:0] pmem_data_i);
  wire [7:0] t48_data_s;
  wire xtal_en_s;
  wire en_clk_s;
  wire t0_s;
  wire t1_s;
  wire [7:0] alu_data_s;
  wire alu_write_accu_s;
  wire alu_write_shadow_s;
  wire alu_write_temp_reg_s;
  wire alu_read_alu_s;
  wire alu_carry_s;
  wire alu_aux_carry_s;
  wire [3:0] alu_op_s;
  wire alu_use_carry_s;
  wire alu_da_high_s;
  wire alu_da_overflow_s;
  wire alu_accu_low_s;
  wire alu_p06_temp_reg_s;
  wire alu_p60_temp_reg_s;
  wire bus_write_bus_s;
  wire bus_read_bus_s;
  wire bus_output_pcl_s;
  wire bus_bidir_bus_s;
  wire [7:0] bus_data_s;
  wire clk_multi_cycle_s;
  wire clk_assert_psen_s;
  wire clk_assert_prog_s;
  wire clk_assert_rd_s;
  wire clk_assert_wr_s;
  wire [2:0] clk_mstate_s;
  wire clk_second_cycle_s;
  wire psen_s;
  wire prog_s;
  wire rd_s;
  wire wr_s;
  wire ale_s;
  wire xtal3_s;
  wire cnd_compute_take_s;
  wire [3:0] cnd_branch_cond_s;
  wire cnd_take_branch_s;
  wire [2:0] cnd_comp_value_s;
  wire cnd_f1_s;
  wire cnd_tf_s;
  wire dm_write_dmem_addr_s;
  wire dm_write_dmem_s;
  wire dm_read_dmem_s;
  wire [1:0] dm_addr_type_s;
  wire [7:0] dm_data_s;
  wire [7:0] dec_data_s;
  wire p1_write_p1_s;
  wire p1_read_p1_s;
  wire p1_read_reg_s;
  wire [7:0] p1_data_s;
  wire p2_write_p2_s;
  wire p2_write_exp_s;
  wire p2_read_p2_s;
  wire p2_read_reg_s;
  wire p2_read_exp_s;
  wire p2_output_pch_s;
  wire [7:0] p2_data_s;
  wire pm_write_pcl_s;
  wire pm_read_pcl_s;
  wire pm_write_pch_s;
  wire pm_read_pch_s;
  wire pm_read_pmem_s;
  wire pm_inc_pc_s;
  wire pm_write_pmem_addr_s;
  wire [7:0] pm_data_s;
  wire [1:0] pm_addr_type_s;
  wire [11:0] pmem_addr_s;
  wire psw_read_psw_s;
  wire psw_read_sp_s;
  wire psw_write_psw_s;
  wire psw_write_sp_s;
  wire psw_carry_s;
  wire psw_aux_carry_s;
  wire psw_f0_s;
  wire psw_bs_s;
  wire psw_special_data_s;
  wire psw_inc_stackp_s;
  wire psw_dec_stackp_s;
  wire psw_write_carry_s;
  wire psw_write_aux_carry_s;
  wire psw_write_f0_s;
  wire psw_write_bs_s;
  wire [7:0] psw_data_s;
  wire tim_overflow_s;
  wire tim_of_s;
  wire tim_read_timer_s;
  wire tim_write_timer_s;
  wire tim_start_t_s;
  wire tim_start_cnt_s;
  wire tim_stop_tcnt_s;
  wire [7:0] tim_data_s;
  wire n26;
  wire n34;
  localparam [7:0] n39 = 8'b11111111;
  localparam [7:0] n40 = 8'b11111111;
  wire \clock_ctrl_b.t0_o ;
  localparam n52 = 1'b0;
  localparam n53 = 1'b0;
  wire [7:0] \use_db_bus_db_bus_b.db_o ;
  wire \use_db_bus_db_bus_b.db_dir_o ;
  wire [7:0] n55;
  wire \decoder_b.t0_dir_o ;
  wire \decoder_b.bus_ibf_int_o ;
  wire \decoder_b.bus_en_dma_o ;
  wire \decoder_b.bus_en_flags_o ;
  wire \decoder_b.bus_write_sts_o ;
  wire \decoder_b.p0_write_p0_o ;
  wire \decoder_b.p0_read_p0_o ;
  wire \decoder_b.adc_sel_an0_o ;
  wire \decoder_b.adc_sel_an1_o ;
  wire \decoder_b.adc_read_adc_o ;
  localparam n66 = 1'b0;
  localparam n67 = 1'b0;
  wire [7:0] \dmem_ctrl_b.dmem_addr_o ;
  wire \dmem_ctrl_b.dmem_we_o ;
  wire [7:0] \dmem_ctrl_b.dmem_data_o ;
  wire n136;
  wire [7:0] \use_p1_p1_b.p1_o ;
  wire \use_p1_p1_b.p1_low_imp_o ;
  wire [7:0] \use_p2_p2_b.p2_o ;
  wire \use_p2_p2_b.p2l_low_imp_o ;
  wire \use_p2_p2_b.p2h_low_imp_o ;
  wire [3:0] n141;
  wire n159;
  wire n161;
  wire n168;
  wire n170;
  wire n177;
  wire n179;
  wire n186;
  wire n188;
  wire n195;
  wire n203;
  assign t0_o = \clock_ctrl_b.t0_o ; //(module output)
  assign t0_dir_o = \decoder_b.t0_dir_o ; //(module output)
  assign rd_n_o = n186; //(module output)
  assign psen_n_o = n168; //(module output)
  assign wr_n_o = n195; //(module output)
  assign ale_o = n159; //(module output)
  assign db_o = \use_db_bus_db_bus_b.db_o ; //(module output)
  assign db_dir_o = \use_db_bus_db_bus_b.db_dir_o ; //(module output)
  assign p2_o = \use_p2_p2_b.p2_o ; //(module output)
  assign p2l_low_imp_o = \use_p2_p2_b.p2l_low_imp_o ; //(module output)
  assign p2h_low_imp_o = \use_p2_p2_b.p2h_low_imp_o ; //(module output)
  assign p1_o = \use_p1_p1_b.p1_o ; //(module output)
  assign p1_low_imp_o = \use_p1_p1_b.p1_low_imp_o ; //(module output)
  assign prog_n_o = n177; //(module output)
  assign xtal3_o = n203; //(module output)
  assign dmem_addr_o = \dmem_ctrl_b.dmem_addr_o ; //(module output)
  assign dmem_we_o = \dmem_ctrl_b.dmem_we_o ; //(module output)
  assign dmem_data_o = \dmem_ctrl_b.dmem_data_o ; //(module output)
  assign pmem_addr_o = pmem_addr_s; //(module output)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\t48_core.vhd:132:10 */
  assign xtal_en_s = n26; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\t48_core.vhd:133:10 */
  assign en_clk_s = n34; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\t48_core.vhd:135:10 */
  assign t0_s = t0_i; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\t48_core.vhd:135:16 */
  assign t1_s = t1_i; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\t48_core.vhd:239:10 */
  assign tim_overflow_s = n136; // (signal)
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\t48_pack-p.vhd:73:5 */
  assign n26 = xtal_en_i ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\t48_pack-p.vhd:73:5 */
  assign n34 = en_clk_i ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\t48_core.vhd:286:3 */
  t48_alu_Brtl alu_b (
    .clk_i(clk_i),
    .res_i(reset_i),
    .en_clk_i(en_clk_s),
    .data_i(t48_data_s),
    .write_accu_i(alu_write_accu_s),
    .write_shadow_i(alu_write_shadow_s),
    .write_temp_reg_i(alu_write_temp_reg_s),
    .read_alu_i(alu_read_alu_s),
    .carry_i(psw_carry_s),
    .alu_op_i(alu_op_s),
    .use_carry_i(alu_use_carry_s),
    .da_high_i(alu_da_high_s),
    .accu_low_i(alu_accu_low_s),
    .p06_temp_reg_i(alu_p06_temp_reg_s),
    .p60_temp_reg_i(alu_p60_temp_reg_s),
    .data_o(alu_data_s),
    .carry_o(alu_carry_s),
    .aux_carry_o(alu_aux_carry_s),
    .da_overflow_o(alu_da_overflow_s));
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\t48_core.vhd:309:3 */
  t48_bus_mux_Brtl bus_mux_b (
    .alu_data_i(alu_data_s),
    .bus_data_i(bus_data_s),
    .dec_data_i(dec_data_s),
    .dm_data_i(dm_data_s),
    .pm_data_i(pm_data_s),
    .p0_data_i(8'b11111111),
    .p1_data_i(p1_data_s),
    .p2_data_i(p2_data_s),
    .psw_data_i(psw_data_s),
    .tim_data_i(tim_data_s),
    .adc_data_i(8'b11111111),
    .data_o(t48_data_s));
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\t48_core.vhd:323:3 */
  t48_clock_ctrl_Brtl_1 clock_ctrl_b (
    .clk_i(clk_i),
    .xtal_i(xtal_i),
    .xtal_en_i(xtal_en_s),
    .res_i(reset_i),
    .en_clk_i(en_clk_s),
    .multi_cycle_i(clk_multi_cycle_s),
    .assert_psen_i(clk_assert_psen_s),
    .assert_prog_i(clk_assert_prog_s),
    .assert_rd_i(clk_assert_rd_s),
    .assert_wr_i(clk_assert_wr_s),
    .xtal3_o(xtal3_s),
    .t0_o(\clock_ctrl_b.t0_o ),
    .mstate_o(clk_mstate_s),
    .second_cycle_o(clk_second_cycle_s),
    .ale_o(ale_s),
    .psen_o(psen_s),
    .prog_o(prog_s),
    .rd_o(rd_s),
    .wr_o(wr_s));
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\t48_core.vhd:349:3 */
  t48_cond_branch_Brtl cond_branch_b (
    .clk_i(clk_i),
    .res_i(reset_i),
    .en_clk_i(en_clk_s),
    .compute_take_i(cnd_compute_take_s),
    .branch_cond_i(cnd_branch_cond_s),
    .accu_i(alu_data_s),
    .t0_i(t0_s),
    .t1_i(t1_s),
    .int_n_i(int_n_i),
    .f0_i(psw_f0_s),
    .f1_i(cnd_f1_s),
    .tf_i(cnd_tf_s),
    .carry_i(psw_carry_s),
    .ibf_i(1'b0),
    .obf_i(1'b0),
    .comp_value_i(cnd_comp_value_s),
    .take_branch_o(cnd_take_branch_s));
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\t48_core.vhd:369:5 */
  t48_db_bus_Brtl use_db_bus_db_bus_b (
    .clk_i(clk_i),
    .res_i(reset_i),
    .en_clk_i(en_clk_s),
    .ea_i(ea_i),
    .data_i(t48_data_s),
    .write_bus_i(bus_write_bus_s),
    .read_bus_i(bus_read_bus_s),
    .output_pcl_i(bus_output_pcl_s),
    .bidir_bus_i(bus_bidir_bus_s),
    .pcl_i(n55),
    .db_i(db_i),
    .data_o(bus_data_s),
    .db_o(\use_db_bus_db_bus_b.db_o ),
    .db_dir_o(\use_db_bus_db_bus_b.db_dir_o ));
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\t48_core.vhd:381:36 */
  assign n55 = pmem_addr_s[7:0]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\t48_core.vhd:394:3 */
  t48_decoder_Brtl_1_0_0_0_0 decoder_b (
    .clk_i(clk_i),
    .res_i(reset_i),
    .en_clk_i(en_clk_s),
    .xtal_i(xtal_i),
    .xtal_en_i(xtal_en_s),
    .ea_i(ea_i),
    .ale_i(ale_s),
    .int_n_i(int_n_i),
    .data_i(t48_data_s),
    .bus_set_f1_i(1'b0),
    .bus_clear_f1_i(1'b0),
    .alu_carry_i(alu_carry_s),
    .alu_da_overflow_i(alu_da_overflow_s),
    .clk_mstate_i(clk_mstate_s),
    .clk_second_cycle_i(clk_second_cycle_s),
    .cnd_take_branch_i(cnd_take_branch_s),
    .psw_carry_i(psw_carry_s),
    .psw_aux_carry_i(psw_aux_carry_s),
    .psw_f0_i(psw_f0_s),
    .tim_overflow_i(tim_overflow_s),
    .t0_dir_o(\decoder_b.t0_dir_o ),
    .data_o(dec_data_s),
    .alu_write_accu_o(alu_write_accu_s),
    .alu_write_shadow_o(alu_write_shadow_s),
    .alu_write_temp_reg_o(alu_write_temp_reg_s),
    .alu_read_alu_o(alu_read_alu_s),
    .bus_write_bus_o(bus_write_bus_s),
    .bus_read_bus_o(bus_read_bus_s),
    .bus_ibf_int_o(),
    .bus_en_dma_o(),
    .bus_en_flags_o(),
    .bus_write_sts_o(),
    .dm_write_dmem_addr_o(dm_write_dmem_addr_s),
    .dm_write_dmem_o(dm_write_dmem_s),
    .dm_read_dmem_o(dm_read_dmem_s),
    .p0_write_p0_o(),
    .p0_read_p0_o(),
    .p1_write_p1_o(p1_write_p1_s),
    .p1_read_p1_o(p1_read_p1_s),
    .p2_write_p2_o(p2_write_p2_s),
    .p2_write_exp_o(p2_write_exp_s),
    .p2_read_p2_o(p2_read_p2_s),
    .p2_read_exp_o(p2_read_exp_s),
    .pm_write_pcl_o(pm_write_pcl_s),
    .pm_read_pcl_o(pm_read_pcl_s),
    .pm_write_pch_o(pm_write_pch_s),
    .pm_read_pch_o(pm_read_pch_s),
    .pm_read_pmem_o(pm_read_pmem_s),
    .psw_read_psw_o(psw_read_psw_s),
    .psw_read_sp_o(psw_read_sp_s),
    .psw_write_psw_o(psw_write_psw_s),
    .psw_write_sp_o(psw_write_sp_s),
    .alu_op_o(alu_op_s),
    .alu_use_carry_o(alu_use_carry_s),
    .alu_da_high_o(alu_da_high_s),
    .alu_accu_low_o(alu_accu_low_s),
    .alu_p06_temp_reg_o(alu_p06_temp_reg_s),
    .alu_p60_temp_reg_o(alu_p60_temp_reg_s),
    .bus_output_pcl_o(bus_output_pcl_s),
    .bus_bidir_bus_o(bus_bidir_bus_s),
    .clk_multi_cycle_o(clk_multi_cycle_s),
    .clk_assert_psen_o(clk_assert_psen_s),
    .clk_assert_prog_o(clk_assert_prog_s),
    .clk_assert_rd_o(clk_assert_rd_s),
    .clk_assert_wr_o(clk_assert_wr_s),
    .cnd_compute_take_o(cnd_compute_take_s),
    .cnd_branch_cond_o(cnd_branch_cond_s),
    .cnd_comp_value_o(cnd_comp_value_s),
    .cnd_f1_o(cnd_f1_s),
    .cnd_tf_o(cnd_tf_s),
    .dm_addr_type_o(dm_addr_type_s),
    .p1_read_reg_o(p1_read_reg_s),
    .p2_read_reg_o(p2_read_reg_s),
    .p2_output_pch_o(p2_output_pch_s),
    .pm_inc_pc_o(pm_inc_pc_s),
    .pm_write_pmem_addr_o(pm_write_pmem_addr_s),
    .pm_addr_type_o(pm_addr_type_s),
    .psw_special_data_o(psw_special_data_s),
    .psw_inc_stackp_o(psw_inc_stackp_s),
    .psw_dec_stackp_o(psw_dec_stackp_s),
    .psw_write_carry_o(psw_write_carry_s),
    .psw_write_aux_carry_o(psw_write_aux_carry_s),
    .psw_write_f0_o(psw_write_f0_s),
    .psw_write_bs_o(psw_write_bs_s),
    .tim_read_timer_o(tim_read_timer_s),
    .tim_write_timer_o(tim_write_timer_s),
    .tim_start_t_o(tim_start_t_s),
    .tim_start_cnt_o(tim_start_cnt_s),
    .tim_stop_tcnt_o(tim_stop_tcnt_s),
    .adc_sel_an0_o(),
    .adc_sel_an1_o(),
    .adc_read_adc_o());
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\t48_core.vhd:482:3 */
  t48_dmem_ctrl_Brtl dmem_ctrl_b (
    .clk_i(clk_i),
    .res_i(reset_i),
    .en_clk_i(en_clk_s),
    .data_i(t48_data_s),
    .write_dmem_addr_i(dm_write_dmem_addr_s),
    .write_dmem_i(dm_write_dmem_s),
    .read_dmem_i(dm_read_dmem_s),
    .addr_type_i(dm_addr_type_s),
    .bank_select_i(psw_bs_s),
    .dmem_data_i(dmem_data_i),
    .data_o(dm_data_s),
    .dmem_addr_o(\dmem_ctrl_b.dmem_addr_o ),
    .dmem_we_o(\dmem_ctrl_b.dmem_we_o ),
    .dmem_data_o(\dmem_ctrl_b.dmem_data_o ));
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\t48_core.vhd:501:5 */
  t48_timer_Brtl_4 use_timer_timer_b (
    .clk_i(clk_i),
    .res_i(reset_i),
    .en_clk_i(en_clk_s),
    .t1_i(t1_s),
    .clk_mstate_i(clk_mstate_s),
    .data_i(t48_data_s),
    .read_timer_i(tim_read_timer_s),
    .write_timer_i(tim_write_timer_s),
    .start_t_i(tim_start_t_s),
    .start_cnt_i(tim_start_cnt_s),
    .stop_tcnt_i(tim_stop_tcnt_s),
    .data_o(tim_data_s),
    .overflow_o(tim_of_s));
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\t48_pack-p.vhd:73:5 */
  assign n136 = tim_of_s ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\t48_core.vhd:530:5 */
  t48_p1_Brtl use_p1_p1_b (
    .clk_i(clk_i),
    .res_i(reset_i),
    .en_clk_i(en_clk_s),
    .data_i(t48_data_s),
    .write_p1_i(p1_write_p1_s),
    .read_p1_i(p1_read_p1_s),
    .read_reg_i(p1_read_reg_s),
    .p1_i(p1_i),
    .data_o(p1_data_s),
    .p1_o(\use_p1_p1_b.p1_o ),
    .p1_low_imp_o(\use_p1_p1_b.p1_low_imp_o ));
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\t48_core.vhd:553:5 */
  t48_p2_Brtl use_p2_p2_b (
    .clk_i(clk_i),
    .res_i(reset_i),
    .en_clk_i(en_clk_s),
    .xtal_i(xtal_i),
    .xtal_en_i(xtal_en_s),
    .data_i(t48_data_s),
    .write_p2_i(p2_write_p2_s),
    .write_exp_i(p2_write_exp_s),
    .read_p2_i(p2_read_p2_s),
    .read_reg_i(p2_read_reg_s),
    .read_exp_i(p2_read_exp_s),
    .output_pch_i(p2_output_pch_s),
    .pch_i(n141),
    .p2_i(p2_i),
    .data_o(p2_data_s),
    .p2_o(\use_p2_p2_b.p2_o ),
    .p2l_low_imp_o(\use_p2_p2_b.p2l_low_imp_o ),
    .p2h_low_imp_o(\use_p2_p2_b.p2h_low_imp_o ));
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\t48_core.vhd:568:37 */
  assign n141 = pmem_addr_s[11:8]; // extract
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\t48_core.vhd:583:3 */
  t48_pmem_ctrl_Brtl pmem_ctrl_b (
    .clk_i(clk_i),
    .res_i(reset_i),
    .en_clk_i(en_clk_s),
    .data_i(t48_data_s),
    .write_pcl_i(pm_write_pcl_s),
    .read_pcl_i(pm_read_pcl_s),
    .write_pch_i(pm_write_pch_s),
    .read_pch_i(pm_read_pch_s),
    .inc_pc_i(pm_inc_pc_s),
    .write_pmem_addr_i(pm_write_pmem_addr_s),
    .addr_type_i(pm_addr_type_s),
    .read_pmem_i(pm_read_pmem_s),
    .pmem_data_i(pmem_data_i),
    .data_o(pm_data_s),
    .pmem_addr_o(pmem_addr_s));
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\t48_core.vhd:602:3 */
  t48_psw_Brtl psw_b (
    .clk_i(clk_i),
    .res_i(reset_i),
    .en_clk_i(en_clk_s),
    .data_i(t48_data_s),
    .read_psw_i(psw_read_psw_s),
    .read_sp_i(psw_read_sp_s),
    .write_psw_i(psw_write_psw_s),
    .write_sp_i(psw_write_sp_s),
    .special_data_i(psw_special_data_s),
    .inc_stackp_i(psw_inc_stackp_s),
    .dec_stackp_i(psw_dec_stackp_s),
    .write_carry_i(psw_write_carry_s),
    .write_aux_carry_i(psw_write_aux_carry_s),
    .write_f0_i(psw_write_f0_s),
    .write_bs_i(psw_write_bs_s),
    .aux_carry_i(alu_aux_carry_s),
    .data_o(psw_data_s),
    .carry_o(psw_carry_s),
    .aux_carry_o(psw_aux_carry_s),
    .f0_o(psw_f0_s),
    .bs_o(psw_bs_s));
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\t48_pack-p.vhd:64:5 */
  assign n159 = ale_s ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\t48_core.vhd:632:30 */
  assign n161 = ~psen_s;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\t48_pack-p.vhd:64:5 */
  assign n168 = n161 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\t48_core.vhd:633:30 */
  assign n170 = ~prog_s;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\t48_pack-p.vhd:64:5 */
  assign n177 = n170 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\t48_core.vhd:634:30 */
  assign n179 = ~rd_s;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\t48_pack-p.vhd:64:5 */
  assign n186 = n179 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\t48_core.vhd:635:30 */
  assign n188 = ~wr_s;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\t48_pack-p.vhd:64:5 */
  assign n195 = n188 ? 1'b1 : 1'b0;
  /*# tmp\pc2086-sidi-20261102\t48-reference\rtl\vhdl\t48_pack-p.vhd:64:5 */
  assign n203 = xtal3_s ? 1'b1 : 1'b0;
endmodule

