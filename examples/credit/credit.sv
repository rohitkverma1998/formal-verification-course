// credit: a credit-based sender (made-up teaching design for Lesson 5).
// The receiver has N buffer slots. The sender starts with N credits, spends one per message,
// and gets one back each time the receiver frees a slot (ret). With no credits left it must wait.
// Lesson 5 plants one bug, switched on with -D BUG, and shrinks N with -D SMALL (default N = 4).
module credit #(parameter int N = 4) (
  input  logic       clk,
  input  logic       rst,      // active-high reset
  input  logic       want,     // upstream has a message to send
  input  logic       ret,      // the receiver returns one credit this cycle
  output logic       send,     // a message goes out this cycle
  output logic [7:0] credits   // credits left
);
  assign send = want && credits != 0;
  always_ff @(posedge clk) begin
    if (rst) credits <= N;
`ifdef BUG
    else if (send) credits <= credits - 1;   // bug: a credit returned in the same cycle is lost
    else if (ret)  credits <= credits + 1;
`else
    else credits <= credits - send + ret;
`endif
  end
endmodule
