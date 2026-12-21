// dly: a configurable delay line (made up for the course, lesson 3 "The challenge of constants").
// out repeats in after `delay` clock cycles (0 to 3). delay comes from a control register,
// so it only changes while the block is idle; the formal wrapper assumes it stays steady.
module dly (
  input  logic       clk, rst,
  input  logic [1:0] delay,
  input  logic       in,
  output logic       out
);
  logic [2:0] sr;   // sr[0] = in one cycle ago, sr[1] = two cycles ago, sr[2] = three
  always_ff @(posedge clk)
    if (rst) sr <= '0;
    else     sr <= {sr[1:0], in};
`ifdef BUG
  assign out = (delay == 2'd0) ? in : sr[delay];          // off by one: one cycle too late
`else
  assign out = (delay == 2'd0) ? in : sr[delay - 2'd1];
`endif
endmodule
