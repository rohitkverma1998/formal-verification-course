// Properties for fifo8.
module fifo8_props (
  input logic       clk, rst, push, pop, full, empty,
  input logic [3:0] count,
  input logic [2:0] wr_ptr, rd_ptr
);

  // The environment never pushes into a full FIFO (an assumption on the input side).
  fifo_no_push_when_full: assume property (@(posedge clk) disable iff (rst) full |-> !push);

  // When the FIFO is full, the two pointers have met.
  full_ptrs_meet: assert property (@(posedge clk) disable iff (rst) full |-> wr_ptr == rd_ptr);

  // The counter never goes above 8.
  count_max_8: assert property (@(posedge clk) disable iff (rst) count <= 4'd8);

`ifdef HELPER
  // Strengthened (inductive) version: add the helper fact "the counter matches the pointer difference".
  full_ptrs_meet_strong: assert property (@(posedge clk) disable iff (rst)
      count <= 4'd8 && count[2:0] == 3'(wr_ptr - rd_ptr) && (!full || wr_ptr == rd_ptr));
`endif

  fill_up_c: cover property (@(posedge clk) disable iff (rst) full);
endmodule

