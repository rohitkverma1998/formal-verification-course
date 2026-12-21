// Formal top for dly: the design plus its properties, with every input left free.
module dly_formal (input logic clk, rst, input logic [1:0] delay, input logic in);
  logic out;
  dly       dut   (.clk(clk), .rst(rst), .delay(delay), .in(in), .out(out));
  dly_props props (.clk(clk), .rst(rst), .delay(delay), .in(in), .out(out));
endmodule
