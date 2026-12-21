// Properties for arb2 (connected to the design by arb2_formal.sv).
module arb2_props (
  input logic       clk, rst,
  input logic [1:0] req, gnt,
  input logic       last_gnt
);

  // At most one grant at a time.
  arb_gnt_onehot: assert property (@(posedge clk) disable iff (rst) |gnt |-> $onehot(gnt));

  // Lesson 3, |-> versus |=> : the grant arrives one cycle after the request.
`ifdef SAME_CYCLE
  gnt0_same_cycle: assert property (@(posedge clk) disable iff (rst) req == 2'b01 |-> gnt[0]);
`else
  gnt0_next_cycle: assert property (@(posedge clk) disable iff (rst) req == 2'b01 |=> gnt[0]);
`endif

  // Fairness: when both ask, the one that lost last time wins next.
  arb_fair_0: assert property (@(posedge clk) disable iff (rst) req == 2'b11 && last_gnt == 1'b1 |=> gnt == 2'b01);
  arb_fair_1: assert property (@(posedge clk) disable iff (rst) req == 2'b11 && last_gnt == 1'b0 |=> gnt == 2'b10);

  // No grant without a request one cycle earlier.
  arb_no_spurious: assert property (@(posedge clk) disable iff (rst) |gnt |-> $past(|req));

  // Lesson 3, reset and disable iff: the same grant rule WITHOUT disable iff.
  // A request made while reset is held is ignored, so the rule fails during reset.
`ifdef NO_DISABLE
  gnt0_no_disable: assert property (@(posedge clk) req == 2'b01 |=> gnt[0]);
`endif

`ifdef DEFAULTS
  // Lesson 3, "Clock edges and default clocking": set the clock and reset once for this module,
  // then write two of the rules above without them. Rules that name their own clock or reset keep theirs.
  default clocking @(posedge clk); endclocking
  default disable iff (rst);
  arb_gnt_onehot_short:  assert property (|gnt |-> $onehot(gnt));
  arb_no_spurious_short: assert property (|gnt |-> $past(|req));
`endif

  // Covers: can each requester win? Can both ask at once?
  gnt0_c:  cover property (@(posedge clk) disable iff (rst) gnt[0]);
  gnt1_c:  cover property (@(posedge clk) disable iff (rst) gnt[1]);
  tie_c:   cover property (@(posedge clk) disable iff (rst) req == 2'b11);
`ifdef PLAN
  // Lesson 3, "Planning properties": the four spec sentences, written exactly as in the lesson.
  plan_1_onehot0: assert property (@(posedge clk) disable iff (rst) $onehot0(gnt));
  for (genvar i = 0; i < 2; i++) begin : REQ
    plan_2_gnt_needs_req:  assert property (@(posedge clk) disable iff (rst) gnt[i] |-> req[i]);
    plan_3_within_4:       assert property (@(posedge clk) disable iff (rst) req[i] |-> ##[1:4] gnt[i]);
    plan_4_req_held:       assume property (@(posedge clk) disable iff (rst) req[i] && !gnt[i] |=> req[i]);
    // The fix for sentence 2: arb2 registers its grant, so the request was high one cycle EARLIER.
    plan_2_fixed:          assert property (@(posedge clk) disable iff (rst) gnt[i] |-> $past(req[i]));
    // The fix for sentence 3: count only requests that are still waiting (not granted in this cycle).
    plan_3_fixed:          assert property (@(posedge clk) disable iff (rst) req[i] && !gnt[i] |-> ##[1:4] gnt[i]);
  end
  plan_both_ask_c:  cover property (@(posedge clk) disable iff (rst) req == 2'b11);
  plan_0_then_1_c:  cover property (@(posedge clk) disable iff (rst) gnt[0] ##1 gnt[1]);
`endif
endmodule

