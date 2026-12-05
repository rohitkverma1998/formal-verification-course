// arb2: a 2-requester round-robin arbiter (made-up teaching design).
// The grant is registered: it appears one clock AFTER the request.
module arb2 (
  input  logic       clk,
  input  logic       rst,       // active-high reset
  input  logic [1:0] req,
  output logic [1:0] gnt,
  output logic       last_gnt   // who won last time (0 or 1)
);
  logic [1:0] nxt;
  always_comb begin
    nxt = 2'b00;
    case (req)
      2'b01: nxt = 2'b01;
      2'b10: nxt = 2'b10;
      2'b11: nxt = last_gnt ? 2'b01 : 2'b10;   // both ask: the one that did NOT win last time
      default: nxt = 2'b00;
    endcase
  end
  always_ff @(posedge clk) begin
    if (rst) begin
      gnt      <= 2'b00;
      last_gnt <= 1'b1;   // so requester 0 wins the first tie
    end else begin
      gnt <= nxt;
      if (|nxt) last_gnt <= nxt[1];
    end
  end
endmodule
