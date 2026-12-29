// Checks for the job unit, plus the setup mistakes this lesson studies. Each mistake is one -D flag.
module jobu_props (input logic clk, rst, req, busy, done, input logic [2:0] cnt);
  wire start = req && !busy;                  // a request the unit accepts

  // ---- the environment (assumptions) ----
`ifdef OVER
  // over-constraining: "the requester waits until busy drops". The real requester does not.
  wait_busy: assume property (@(posedge clk) busy |-> !req);
`endif
`ifdef CONTRA
  // two assumptions from two people that contradict each other whenever busy = 1
  wait_busy: assume property (@(posedge clk) busy |-> !req);   // "requester waits while busy"
  hold_req:  assume property (@(posedge clk) busy |-> req);    // "requester holds req while busy"
`endif
`ifdef RSTBUG
  // meant: "reset in the first cycle". Written: reset in EVERY cycle.
  in_reset:  assume property (@(posedge clk) rst);
`endif

  // ---- the checks ----
`ifdef SWAP
  done_in_4: assume property (@(posedge clk) disable iff (rst) start |-> ##4 done);   // typed assume, meant assert
`else
  done_in_4: assert property (@(posedge clk) disable iff (rst) start |-> ##4 done);
`endif
  cnt_ok:    assert property (@(posedge clk) disable iff (rst) cnt <= 3'd3);
`ifdef WEAK
  job_end:   assert property (@(posedge clk) disable iff (rst) busy && cnt == 3'd4 |-> done);  // count never reaches 4
  cnt_max:   assert property (@(posedge clk) disable iff (rst) cnt <= 3'd7);                   // 3 bits are never above 7
`endif

  // ---- covers: can the interesting things happen at all? ----
  start_c:    cover property (@(posedge clk) disable iff (rst) start);
  done_c:     cover property (@(posedge clk) disable iff (rst) done);
  req_busy_c: cover property (@(posedge clk) disable iff (rst) req && busy);
`ifdef WEAK
  end4_c:     cover property (@(posedge clk) disable iff (rst) busy && cnt == 3'd4);    // job_end's trigger
`endif
endmodule
