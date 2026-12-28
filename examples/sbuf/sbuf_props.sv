// Verification properties for sbuf (connected by sbuf_formal.sv). Black-box style: only ports are used.
module sbuf_props #(parameter int W = 8) (
  input logic         clk, rst, in_valid, in_ready, out_valid, out_ready, mark,
  input logic [7:0]   in_data, out_data,
  input logic [1:0]   level,
  input logic [W-1:0] seen
);
  wire push = in_valid && in_ready;
  wire pop  = out_valid && out_ready;

  // ---- Modeling code: remember last cycle (reset to 0, so no false alarm right after reset) ----
  logic         p_in_wait, p_out_wait, p_pop;
  logic [7:0]   p_in_data, p_out_data;
  logic [W-1:0] p_seen;
  logic [1:0]   lows;      // cycles in a row that out_ready has been low
  always_ff @(posedge clk)
    if (rst) begin p_in_wait <= 0; p_out_wait <= 0; p_pop <= 0; p_in_data <= 0; p_out_data <= 0; p_seen <= 0; lows <= 0; end
    else begin
      p_in_wait  <= in_valid && !in_ready;  p_in_data  <= in_data;
      p_out_wait <= out_valid && !out_ready; p_out_data <= out_data;
      p_pop <= pop; p_seen <= seen;
      lows  <= out_ready ? 2'd0 : (lows == 2'd3 ? 2'd3 : lows + 2'd1);
    end

  // ---- Assumptions: the rules the neighbours promise ----
  // Upstream keeps a byte steady until it is taken (the valid/ready rule).
  in_hold:    assume property (@(posedge clk) disable iff (rst) p_in_wait |-> in_valid && in_data == p_in_data);
  // Downstream is never busy for more than 2 cycles in a row (-D NO_GAP drops this rule).
`ifndef NO_GAP
  ready_gap:  assume property (@(posedge clk) disable iff (rst) lows == 2 |-> out_ready);
`endif

  // ---- Modeling code: follow ONE byte, chosen by the tool (mark), from input to output ----
  logic       tracking, done;
  logic [7:0] td;        // its value
  logic [1:0] ahead;     // bytes in front of it
  logic [3:0] age;       // cycles since it entered
  always_ff @(posedge clk)
    if (rst) begin tracking <= 0; done <= 0; ahead <= 0; age <= 0; td <= 0; end
    else if (!tracking && !done && push && mark) begin
      tracking <= 1; td <= in_data; ahead <= level - pop; age <= 0;
    end else if (tracking) begin
      age <= age + 1;
      if (pop) begin
        if (ahead == 0) begin tracking <= 0; done <= 1; end
        else ahead <= ahead - 1;
      end
    end

  // ---- Assertions ----
  out_hold:   assert property (@(posedge clk) disable iff (rst) p_out_wait |-> out_valid && out_data == p_out_data);
  level_ok:   assert property (@(posedge clk) disable iff (rst) level <= 2);
  data_ok:    assert property (@(posedge clk) disable iff (rst) tracking && ahead == 0 |-> out_valid && out_data == td);
  latency:    assert property (@(posedge clk) disable iff (rst) tracking |-> age <= 4);
  seen_step:  assert property (@(posedge clk) disable iff (rst) p_pop && p_seen != {W{1'b1}} |-> seen == p_seen + 1);
  seen_sat:   assert property (@(posedge clk) disable iff (rst) p_seen == {W{1'b1}} |-> seen == {W{1'b1}});

  // ---- Covers ----
  full_c:     cover property (@(posedge clk) disable iff (rst) !in_ready);
  both_c:     cover property (@(posedge clk) disable iff (rst) push && pop);
  tracked_c:  cover property (@(posedge clk) disable iff (rst) tracking && ahead == 0 && pop);
  slow_c:     cover property (@(posedge clk) disable iff (rst) tracking && age == 4);
  sat_c:      cover property (@(posedge clk) disable iff (rst) seen == {W{1'b1}});
endmodule
