// Properties for dly (connected to the design by dly_formal.sv).
module dly_props (
  input logic       clk, rst,
  input logic [1:0] delay,
  input logic       in, out
);

  // The delay is a control register: it does not change while we check (outside reset).
  am_delay_stable: assume property (@(posedge clk) disable iff (rst) $stable(delay));

`ifdef VAR_DELAY
  // First try: the delay comes from a signal. Delays in ## must be constants, so this does not compile.
  bad_delay: assert property (@(posedge clk) disable iff (rst) in |-> ##delay out);
`else
  // The fix: a generate loop makes one assertion per possible delay; each i is a constant.
  for (genvar i = 0; i <= 3; i++) begin : DEL
    good_delay: assert property (@(posedge clk) disable iff (rst) (in && delay == i) |-> ##i out);
  end
`endif

endmodule
