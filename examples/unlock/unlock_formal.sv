// Formal top for unlock: the design plus its properties, with every input left free.
module unlock_formal (input logic clk, rst, input logic [1:0] cmd, input logic [15:0] key, input logic test_mode);
  logic unlocked;
  unlock       dut   (.clk(clk), .rst(rst), .cmd(cmd), .key(key), .test_mode(test_mode), .unlocked(unlocked));
  unlock_props props (.clk(clk), .rst(rst), .cmd(cmd), .key(key), .test_mode(test_mode), .unlocked(unlocked));
endmodule
