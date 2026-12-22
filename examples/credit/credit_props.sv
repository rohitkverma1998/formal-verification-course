// Exploration properties for credit (connected to the design by credit_formal.sv).
module credit_props #(parameter int N = 4) (
  input logic       clk, rst, want, ret, send,
  input logic [7:0] credits
);
  // Modeling code: how many credits the receiver holds right now (messages sent, slots not yet freed).
  logic [7:0] owed;
  always_ff @(posedge clk)
    if (rst) owed <= '0;
    else     owed <= owed + send - ret;

  // Assumption: the receiver only returns credits it really holds.
`ifndef NO_OWED_ASSUME
  ret_only_if_owed: assume property (@(posedge clk) disable iff (rst) ret |-> owed != 0);
`endif
  // A tempting "simplification" that is far too strong (Lesson 5 shows what it hides).
`ifdef OVER
  no_same_cycle:    assume property (@(posedge clk) disable iff (rst) !(want && ret));
`endif

  // Covers: questions about the design ("show me ...").
  empty_c:     cover property (@(posedge clk) disable iff (rst) credits == 0);
  refill_c:    cover property (@(posedge clk) disable iff (rst) credits == 0 ##1 credits != 0 [*1:8] ##0 credits == N);
  send_ret_c:  cover property (@(posedge clk) disable iff (rst) send && ret);
  bypass_c:    cover property (@(posedge clk) disable iff (rst) credits == 0 && ret && send);
  stream6_c:   cover property (@(posedge clk) disable iff (rst) send [*6]);

  // Assertions: rules the designer believes.
  credits_max: assert property (@(posedge clk) disable iff (rst) credits <= N);
  no_overspend: assert property (@(posedge clk) disable iff (rst) credits == 0 |-> !send);
  conserve:    assert property (@(posedge clk) disable iff (rst) credits + owed == N);
endmodule
