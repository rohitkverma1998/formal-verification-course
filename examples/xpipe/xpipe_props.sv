// X-propagation checks for xpipe, the "two copies" way.
// An X is a value nobody knows: it could be 0 or it could be 1. Copy a and copy b of the design get the
// same reset and the same valid inputs, but every unknown is chosen SEPARATELY for each copy:
//   - flops without reset start with any value, independently in a and b;
//   - in_data is free in each copy whenever in_valid = 0 (junk on the bus).
// If an output can differ between the copies, it depends on an unknown value: an X reached it.
module xpipe_props (
  input logic       clk, rst, in_valid,
  input logic [7:0] in_data_a, in_data_b,
  input logic       out_valid_a, out_valid_b,
  input logic [7:0] out_data_a, out_data_b,
  input logic [1:0] tag_a, tag_b,
  input logic       err_a, err_b,
  input logic [7:0] d1_a, d1_b
);
  // a real byte is the same in both copies; only junk may differ
`ifndef NO_SAME_BYTE
  same_byte: assume property (@(posedge clk) in_valid |-> in_data_a == in_data_b);
`endif

  valid_known: assert property (@(posedge clk) disable iff (rst) out_valid_a == out_valid_b);
  data_known:  assert property (@(posedge clk) disable iff (rst) out_valid_a |-> out_data_a == out_data_b);
  tag_known:   assert property (@(posedge clk) disable iff (rst) tag_a == tag_b);
  err_known:   assert property (@(posedge clk) disable iff (rst) err_a == err_b);

  // X inside the design is allowed: the first stage really can hold different junk in the two copies
  x_inside_c:  cover property (@(posedge clk) disable iff (rst) d1_a != d1_b);
  byte_out_c:  cover property (@(posedge clk) disable iff (rst) out_valid_a);
  err_c:       cover property (@(posedge clk) disable iff (rst) err_a);
endmodule
