// chip: a tiny made-up chip top for Lesson 7 (connectivity checking).
// Four blocks are wired together at the top level:
//   timer, uart and gpio each raise an interrupt; the interrupt controller (intc) collects them
//   and drives cpu_irq through one flop. Pad 0 carries the uart's tx line in normal mode and the
//   test port's tdo line in test mode (test_mode = 1). Interrupt input 3 is a spare, tied to 0.
// Lesson 7 plants two wiring bugs: -D BUG_SWAP (uart and gpio interrupts swapped at the intc)
// and -D BUG_MUX (the pad mux select is inverted). -D BUG_TIE ties the timer's enable to 0 by mistake,
// so the timer interrupt can never fire (a "dead" source that a connection check alone does not notice).
module timer (input logic clk, rst, en, output logic irq);
  logic [2:0] cnt;
  always_ff @(posedge clk) if (rst) cnt <= 0; else if (en) cnt <= cnt + 1;
  assign irq = en && cnt == 7;
endmodule

module uart (input logic clk, rst, rx, send, output logic tx, irq);
  logic last_rx;
  always_ff @(posedge clk) if (rst) begin last_rx <= 1; tx <= 1; end
                           else begin last_rx <= rx; tx <= send ? 1'b0 : 1'b1; end
  assign irq = last_rx && !rx;                     // falling edge on rx = start of a byte
endmodule

module gpio (input logic clk, rst, input logic [3:0] pins, output logic irq);
  logic [3:0] last;
  always_ff @(posedge clk) if (rst) last <= 0; else last <= pins;
  assign irq = |(pins & ~last);                    // any pin rose
endmodule

module intc (input logic clk, rst, input logic [3:0] irq_in, input logic [3:0] mask, output logic cpu_irq);
  wire any = |(irq_in & mask);                     // some enabled interrupt is raised
  always_ff @(posedge clk) if (rst) cpu_irq <= 0; else cpu_irq <= any;
endmodule

module tap (input logic clk, rst, tdi, output logic tdo);
  always_ff @(posedge clk) if (rst) tdo <= 0; else tdo <= tdi;
endmodule

module chip (
  input  logic       clk, rst,
  input  logic       test_mode,      // 1 = chip test mode
  input  logic       timer_en, uart_rx, uart_send, tdi,
  input  logic [3:0] gpio_pins, irq_mask,
  output logic       pad0,           // shared pad: uart tx (normal) or tdo (test)
  output logic       cpu_irq
);
  logic timer_irq, uart_irq, uart_tx, gpio_irq, tdo;
  logic [3:0] irqs;
`ifdef BUG_TIE
  timer u_timer (.clk, .rst, .en(1'b0), .irq(timer_irq));     // enable tied off by mistake
`else
  timer u_timer (.clk, .rst, .en(timer_en), .irq(timer_irq));
`endif
  uart  u_uart  (.clk, .rst, .rx(uart_rx), .send(uart_send), .tx(uart_tx), .irq(uart_irq));
  gpio  u_gpio  (.clk, .rst, .pins(gpio_pins), .irq(gpio_irq));
  tap   u_tap   (.clk, .rst, .tdi, .tdo);
`ifdef BUG_SWAP
  assign irqs = {1'b0, uart_irq, gpio_irq, timer_irq};        // uart and gpio swapped
`else
  assign irqs = {1'b0, gpio_irq, uart_irq, timer_irq};
`endif
  intc  u_intc  (.clk, .rst, .irq_in(irqs), .mask(irq_mask), .cpu_irq);
`ifdef BUG_MUX
  assign pad0 = test_mode ? uart_tx : tdo;                    // select inverted
`else
  assign pad0 = test_mode ? tdo : uart_tx;
`endif
endmodule
