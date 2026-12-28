// Formal top for the X-propagation check: two copies of xpipe side by side, every input left free.
// -D NO_SAME_BYTE drops the assumption that real bytes are equal in both copies (a wrong setup).
module xpipe_formal (input logic clk, rst, in_valid, input logic [7:0] in_data_a, in_data_b);
  logic       out_valid_a, out_valid_b, err_a, err_b;
  logic [7:0] out_data_a, out_data_b;
  logic [1:0] tag_a, tag_b;
  xpipe a (.clk, .rst, .in_valid, .in_data(in_data_a), .out_valid(out_valid_a), .out_data(out_data_a), .tag(tag_a), .err(err_a));
  xpipe b (.clk, .rst, .in_valid, .in_data(in_data_b), .out_valid(out_valid_b), .out_data(out_data_b), .tag(tag_b), .err(err_b));
  wire [7:0] d1_a = a.d1, d1_b = b.d1;
  xpipe_props props (.clk, .rst, .in_valid, .in_data_a, .in_data_b, .out_valid_a, .out_valid_b, .out_data_a, .out_data_b,
                     .tag_a, .tag_b, .err_a, .err_b, .d1_a, .d1_b);
endmodule
