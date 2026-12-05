// fifo8: an 8-entry FIFO (made-up teaching design).
// It keeps a separate entry counter next to the read and write pointers.
module fifo8 (
  input  logic       clk,
  input  logic       rst,
  input  logic       push,
  input  logic       pop,
  input  logic [7:0] din,
  output logic [7:0] dout,
  output logic       full,
  output logic       empty,
  output logic [3:0] count,
  output logic [2:0] wr_ptr,
  output logic [2:0] rd_ptr
);
  logic [7:0] mem [8];
  wire do_push = push && !full;
  wire do_pop  = pop  && !empty;

  assign full  = (count == 4'd8);
  assign empty = (count == 4'd0);
  assign dout  = mem[rd_ptr];

  always_ff @(posedge clk) begin
    if (rst) begin
      wr_ptr <= '0; rd_ptr <= '0; count <= '0;
    end else begin
      if (do_push) begin mem[wr_ptr] <= din; wr_ptr <= wr_ptr + 3'd1; end
      if (do_pop)  rd_ptr <= rd_ptr + 3'd1;
`ifdef BUG
      if (do_push && !do_pop) count <= count + 4'd1;
      else if (do_pop)        count <= count - 4'd1;   // bug: push and pop together still counts down
`else
      if (do_push && !do_pop)      count <= count + 4'd1;
      else if (do_pop && !do_push) count <= count - 4'd1;
`endif
    end
  end
endmodule
