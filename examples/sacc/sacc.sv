// sacc: a saturating accumulator (the RTL = the "golden" model for equivalence checking).
// Every enabled cycle it adds din to acc; when the sum would pass 255 it sticks at 255 (FF).
module sacc (input clk, rst, en, input [7:0] din, output [7:0] sum, output full);
  reg  [7:0] acc;
  wire [8:0] s = acc + din;              // 9 bits: bit 8 = the sum went past 255
  always @(posedge clk)
    if (rst)     acc <= 8'h00;
    else if (en) acc <= s[8] ? 8'hFF : s[7:0];
  assign sum  = acc;
  assign full = (acc == 8'hFF);
endmodule
