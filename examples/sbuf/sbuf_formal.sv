// Formal top for sbuf: the design plus its properties, with every input left free.
// -D SMALL shrinks the packet counter from 8 bits to 3 bits (same logic, far shallower).
// -D STRONG adds strengthened (inductive) versions of three checks, for full proofs with --k-induction.
module sbuf_formal (input logic clk, rst, in_valid, out_ready, mark, input logic [7:0] in_data);
`ifdef SMALL
  localparam int W = 3;
`else
  localparam int W = 8;
`endif
  logic in_ready, out_valid; logic [7:0] out_data; logic [1:0] level; logic [W-1:0] seen;
  sbuf       #(.W(W)) dut   (.clk(clk), .rst(rst), .in_valid(in_valid), .in_data(in_data), .in_ready(in_ready),
                             .out_valid(out_valid), .out_data(out_data), .out_ready(out_ready), .level(level), .seen(seen));
  sbuf_props #(.W(W)) props (.clk(clk), .rst(rst), .in_valid(in_valid), .in_ready(in_ready), .out_valid(out_valid),
                             .out_ready(out_ready), .mark(mark), .in_data(in_data), .out_data(out_data), .level(level), .seen(seen));
`ifdef STRONG
  // White-box fact about the design: the two pointers differ exactly when one byte is held.
  wire ptr_inv = dut.level <= 2 && ((dut.wr_ptr != dut.rd_ptr) == (dut.level == 1));
  // Each strengthened check = the original check AND the facts it needs (the free tool proves
  // every property on its own, so helper facts must be joined into the same property).
  out_hold_s: assert property (@(posedge clk) disable iff (rst)
                ptr_inv && (props.p_out_wait -> out_valid && out_data == props.p_out_data));
  data_s:     assert property (@(posedge clk) disable iff (rst) ptr_inv &&
                (props.tracking -> props.ahead < dut.level && dut.mem[dut.rd_ptr ^ props.ahead[0]] == props.td) &&
                (props.tracking && props.ahead == 0 -> out_valid && out_data == props.td));
  latency_s:  assert property (@(posedge clk) disable iff (rst) ptr_inv && props.lows <= 2 &&
                (props.tracking -> props.ahead < dut.level && props.age <= 4));
`endif
endmodule
