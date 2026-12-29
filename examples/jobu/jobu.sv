// jobu: a small job unit. When the unit is idle (busy = 0), a request (req = 1) starts a job.
// A job keeps the unit busy for 4 cycles while cnt counts 0, 1, 2, 3; done = 1 in the cycle cnt reaches 3.
// The spec says: a request that arrives while the unit is busy is IGNORED.
//
// This version has a real bug: a request while busy restarts the job (cnt goes back to 0), so done comes late.
// -D FIXED removes the bug. -D MUT_EARLY / MUT_STUCK / MUT_WRAP plant small deliberate changes (mutations)
// in the fixed design, to test whether the checks notice them.
module jobu (input  logic clk, rst, req,
             output logic busy, done,
             output logic [2:0] cnt);
`ifdef MUT_EARLY
  assign done = busy && (cnt == 3'd2);        // mutation: done one cycle early
`elsif MUT_STUCK
  assign done = 1'b0;                         // mutation: done never comes
`else
  assign done = busy && (cnt == 3'd3);
`endif

  always_ff @(posedge clk) begin
    if (rst) begin
      busy <= 1'b0;
      cnt  <= 3'd0;
    end else if (!busy) begin
      if (req) begin                          // idle + request: start a job
        busy <= 1'b1;
        cnt  <= 3'd0;
      end
`ifndef FIXED
    end else if (req) begin                   // BUG: a request while busy restarts the job
      cnt <= 3'd0;
`endif
`ifdef MUT_WRAP
    end else if (cnt == 3'd7) begin           // mutation: the job runs on to 7 before it ends
`else
    end else if (cnt == 3'd3) begin           // last cycle of the job
`endif
      busy <= 1'b0;
    end else begin
      cnt <= cnt + 3'd1;
    end
  end
endmodule
