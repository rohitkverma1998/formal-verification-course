// pktfsm: the controller that frames a packet: a header beat, body beats while "more" is 1, a tail beat.
//   IDLE --start--> HEAD --> BODY --(more = 0)--> TAIL --> IDLE      (BODY stays while more = 1)
// Two versions of the SAME controller for sequential equivalence checking:
//   pktfsm_old: the state in 2 bits (binary code)      IDLE 0, HEAD 1, BODY 2, TAIL 3
//   pktfsm_new: the state in 4 bits (one-hot code, one flop per state), rewritten for speed
// Planted bugs in the new version: -D BUG_SKIP (BODY ends straight in IDLE, the tail beat is lost)
//                                  -D BUG_RST  (reset puts the new version in HEAD instead of IDLE)
module pktfsm_old (input logic clk, rst, start, more, output logic busy, sop, eop);
  logic [1:0] st;                                    // 0 IDLE, 1 HEAD, 2 BODY, 3 TAIL
  always_ff @(posedge clk)
    if (rst) st <= 2'd0;
    else case (st)
      2'd0: if (start) st <= 2'd1;
      2'd1: st <= 2'd2;
      2'd2: if (!more) st <= 2'd3;
      2'd3: st <= 2'd0;
    endcase
  assign busy = (st != 2'd0);
  assign sop  = (st == 2'd1);                        // start of packet: the header beat
  assign eop  = (st == 2'd3);                        // end of packet: the tail beat
endmodule

module pktfsm_new (input logic clk, rst, start, more, output logic busy, sop, eop);
  logic [3:0] oh;                                    // bit 0 IDLE, bit 1 HEAD, bit 2 BODY, bit 3 TAIL
  always_ff @(posedge clk)
`ifdef BUG_RST
    if (rst) oh <= 4'b0010;                          // BUG: resets to HEAD
`else
    if (rst) oh <= 4'b0001;
`endif
    else begin
      oh[0] <= (oh[0] && !start) || oh[3]
`ifdef BUG_SKIP
               || (oh[2] && !more)                   // BUG: BODY goes straight back to IDLE
`endif
               ;
      oh[1] <= oh[0] && start;
      oh[2] <= oh[1] || (oh[2] && more);
`ifdef BUG_SKIP
      oh[3] <= 1'b0;
`else
      oh[3] <= oh[2] && !more;
`endif
    end
  assign busy = !oh[0];
  assign sop  = oh[1];
  assign eop  = oh[3];
endmodule
