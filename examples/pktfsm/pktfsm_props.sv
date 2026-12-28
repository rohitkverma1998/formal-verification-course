// Sequential equivalence checks: in every cycle after reset, the new version's outputs equal the old one's.
// -D MAP joins the state map into each check: the one-hot state must be the old state, decoded
// (st = 0 <-> oh = 0001, 1 <-> 0010, 2 <-> 0100, 3 <-> 1000). Induction needs this fact (see lesson 6).
module pktfsm_props (input logic clk, rst, busy_o, sop_o, eop_o, busy_n, sop_n, eop_n,
                     input logic [1:0] st, input logic [3:0] oh);
`ifdef MAP
  wire map_ok = (oh == 4'b0001 << st);
`else
  wire map_ok = 1'b1;
`endif
  same_busy: assert property (@(posedge clk) disable iff (rst) map_ok && busy_n == busy_o);
  same_sop:  assert property (@(posedge clk) disable iff (rst) map_ok && sop_n  == sop_o);
  same_eop:  assert property (@(posedge clk) disable iff (rst) map_ok && eop_n  == eop_o);

  // covers: the old version really does every step, so the checks are not passing for nothing
  head_c:  cover property (@(posedge clk) disable iff (rst) sop_o);
  long_c:  cover property (@(posedge clk) disable iff (rst) st == 2'd2 ##1 st == 2'd2);   // 2 body beats
  tail_c:  cover property (@(posedge clk) disable iff (rst) eop_o);
endmodule
