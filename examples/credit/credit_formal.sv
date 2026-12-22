// Formal top for credit: the design plus its properties, with every input left free.
// -D BIG explores the full-size design (32 credits) instead of the shrunk one (4 credits).
module credit_formal (input logic clk, rst, want, ret);
`ifdef BIG
  localparam int N = 32;
`else
  localparam int N = 4;
`endif
  logic       send;
  logic [7:0] credits;
  credit       #(.N(N)) dut   (.clk(clk), .rst(rst), .want(want), .ret(ret), .send(send), .credits(credits));
  credit_props #(.N(N)) props (.clk(clk), .rst(rst), .want(want), .ret(ret), .send(send), .credits(credits));
endmodule
