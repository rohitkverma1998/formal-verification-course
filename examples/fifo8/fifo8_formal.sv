// Formal top for fifo8: the design plus its properties, with every input left free.
module fifo8_formal (input logic clk, rst, push, pop, input logic [7:0] din);
  logic [7:0] dout; logic full, empty; logic [3:0] count; logic [2:0] wr_ptr, rd_ptr;
  fifo8 dut (.clk(clk), .rst(rst), .push(push), .pop(pop), .din(din), .dout(dout), .full(full), .empty(empty),
             .count(count), .wr_ptr(wr_ptr), .rd_ptr(rd_ptr));
  fifo8_props props (.clk(clk), .rst(rst), .push(push), .pop(pop), .full(full), .empty(empty),
                     .count(count), .wr_ptr(wr_ptr), .rd_ptr(rd_ptr));
endmodule
