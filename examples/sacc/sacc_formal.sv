// Formal top for checking the gate netlist against the RTL with a model checker, cycle by cycle from reset:
// both versions get the same reset and the same inputs; the checks say their outputs must always match.
// -D ECO checks the hand-edited netlist; the default is the plain synthesis netlist.
module sacc_formal (input logic clk, rst, en, input logic [7:0] din);
  logic [7:0] sum_g, sum_i;   // g = golden (the RTL), i = implementation (the gates)
  logic       full_g, full_i;
  sacc gold (.clk, .rst, .en, .din, .sum(sum_g), .full(full_g));
`ifdef ECO
  sacc_gates_eco gate (.clk, .rst, .en, .din, .sum(sum_i), .full(full_i));
`else
  sacc_gates     gate (.clk, .rst, .en, .din, .sum(sum_i), .full(full_i));
`endif
  sacc_props props (.clk, .rst, .sum_g, .sum_i, .full_g, .full_i);
endmodule
