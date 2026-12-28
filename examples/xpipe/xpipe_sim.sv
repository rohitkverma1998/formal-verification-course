// A plain simulation of xpipe (Lesson 7): reset, two idle cycles with junk (X) on in_data,
// then two real bytes. Run with the free Icarus Verilog simulator:
//   iverilog -g2012 -D BUG_ERR -D BUG_NORST -o sim xpipe.sv xpipe_sim.sv && vvp sim
module xpipe_sim;
  logic clk = 0, rst = 1, in_valid = 0;
  logic [7:0] in_data = 8'hxx;
  logic out_valid, err; logic [7:0] out_data; logic [1:0] tag;
  xpipe dut (.clk, .rst, .in_valid, .in_data, .out_valid, .out_data, .tag, .err);
  always #5 clk = !clk;
  initial begin
    $display("cycle rst in_valid in_data | d1 v1 | out_valid out_data tag err");
    for (int c = 0; c < 8; c++) begin
      rst      = (c == 0);
      in_valid = (c == 3 || c == 4);
      in_data  = (c == 3) ? 8'h12 : (c == 4) ? 8'h34 : 8'hxx;   // junk (X) when not valid
      #1 $display("%5d %3b %8b %7h | %2h %2b | %9b %8h %3b %3b", c, rst, in_valid, in_data, dut.d1, dut.v1,
                  out_valid, out_data, tag, err);
      @(posedge clk); #1;
    end
    $finish;
  end
endmodule
