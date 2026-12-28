// sbuf: a 2-entry valid/ready buffer with a packet counter (made-up teaching design for Lesson 6).
// Upstream offers a byte with in_valid; it is taken when in_ready is also high.
// Downstream sees out_valid/out_data; a byte leaves when out_ready is also high.
// seen counts the bytes that left, and must stop (saturate) at its maximum value.
// Lesson 6 plants two bugs: -D BUG_DATA (shallow) and -D BUG_WRAP (deep). -D SMALL shrinks seen to 3 bits.
module sbuf #(parameter int W = 8) (
  input  logic         clk,
  input  logic         rst,        // active-high reset
  input  logic         in_valid,
  input  logic [7:0]   in_data,
  output logic         in_ready,
  output logic         out_valid,
  output logic [7:0]   out_data,
  input  logic         out_ready,
  output logic [1:0]   level,      // bytes held right now (0, 1 or 2)
  output logic [W-1:0] seen        // bytes delivered so far, saturating
);
  logic [7:0] mem [2];
  logic       wr_ptr, rd_ptr;
  logic       push, pop;

  assign in_ready  = level != 2;
  assign out_valid = level != 0;
  assign out_data  = mem[rd_ptr];
  assign push      = in_valid && in_ready;
  assign pop       = out_valid && out_ready;

  always_ff @(posedge clk) begin
    if (rst) begin
      wr_ptr <= 0; rd_ptr <= 0; level <= 0; seen <= '0;
    end else begin
`ifdef BUG_DATA
      // "optimisation": when one byte is held and it leaves while a new one arrives,
      // reuse the slot being freed. Wrong: rd_ptr then points at a stale slot.
      if (push) begin
        if (pop && level == 1) mem[rd_ptr] <= in_data;
        else                   mem[wr_ptr] <= in_data;
      end
      if (push && !(pop && level == 1)) wr_ptr <= !wr_ptr;
`else
      if (push) begin mem[wr_ptr] <= in_data; wr_ptr <= !wr_ptr; end
`endif
      if (pop)  rd_ptr <= !rd_ptr;
      level <= level + push - pop;
`ifdef BUG_WRAP
      if (pop) seen <= seen + 1;                                   // wraps back to 0
`else
      if (pop && seen != {W{1'b1}}) seen <= seen + 1;              // saturates
`endif
    end
  end
endmodule
