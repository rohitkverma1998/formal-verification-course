// Formal top for arb2: the design plus its properties, with every input left free.
module arb2_formal (input logic clk, rst, input logic [1:0] req);
  logic [1:0] gnt; logic last_gnt;
  arb2       dut   (.clk(clk), .rst(rst), .req(req), .gnt(gnt), .last_gnt(last_gnt));
  arb2_props props (.clk(clk), .rst(rst), .req(req), .gnt(gnt), .last_gnt(last_gnt));
endmodule
