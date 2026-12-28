// Formal top for sequential equivalence: the old and the new controller side by side, the SAME inputs into
// both, the same reset. Nothing inside is matched up: the two state encodings are completely different.
module pktfsm_formal (input logic clk, rst, start, more);
  logic busy_o, sop_o, eop_o, busy_n, sop_n, eop_n;     // o = old version (golden), n = new version
  pktfsm_old old_v (.clk, .rst, .start, .more, .busy(busy_o), .sop(sop_o), .eop(eop_o));
  pktfsm_new new_v (.clk, .rst, .start, .more, .busy(busy_n), .sop(sop_n), .eop(eop_n));
  wire [1:0] st = old_v.st;
  wire [3:0] oh = new_v.oh;
  pktfsm_props props (.clk, .rst, .busy_o, .sop_o, .eop_o, .busy_n, .sop_n, .eop_n, .st, .oh);
endmodule
