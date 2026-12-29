// Formal top: the job unit, its checks, and free inputs (req can be anything in every cycle).
// Like many real setups, the checks are switched on by a define (-D CHECKS). Forget it and nothing is checked.
module jobu_formal (input logic clk, rst, req);
  logic busy, done;
  logic [2:0] cnt;
  jobu dut (.clk, .rst, .req, .busy, .done, .cnt);
`ifdef CHECKS
  jobu_props props (.clk, .rst, .req, .busy, .done, .cnt);   // the checks are built only with -D CHECKS
`endif
endmodule
