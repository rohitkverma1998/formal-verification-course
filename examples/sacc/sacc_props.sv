// The equivalence checks: the same inputs must give the same outputs in every cycle.
module sacc_props (input logic clk, rst, input logic [7:0] sum_g, sum_i, input logic full_g, full_i);
  same_sum:  assert property (@(posedge clk) disable iff (rst) sum_i == sum_g);
`ifdef MAP
  // the key-point fact joined in: the flops inside match (here sum IS the flops), so induction can use it
  same_full: assert property (@(posedge clk) disable iff (rst) sum_i == sum_g && full_i == full_g);
`else
  same_full: assert property (@(posedge clk) disable iff (rst) full_i == full_g);
`endif
endmodule
