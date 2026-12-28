// regs: a small register block for Lesson 7 (register checking). Made-up teaching design.
// Bus: one write or read per cycle. we = 1 writes wdata to address addr; rdata always shows the
// register at addr (0 for an address with no register).
//   0x0 CTRL    bit 0 EN (read/write), bits 3:1 MODE (read/write), bits 7:4 reserved (read as 0)
//   0x1 STATUS  read-only copy of hw_status; writes are ignored
//   0x2 IRQ     bits 3:0 set by hardware events, cleared by software writing 1 (write-1-to-clear)
//   0x3 SCRATCH read/write, resets to 0xA5
// Lesson 7 plants three bugs: -D BUG_W1C (IRQ is written like a normal register),
// -D BUG_DECODE (only the low 2 address bits are decoded) and -D BUG_RESET (SCRATCH resets to 0x5A).
module regs (
  input  logic       clk,
  input  logic       rst,          // active-high reset
  input  logic       we,
  input  logic [3:0] addr,
  input  logic [7:0] wdata,
  output logic [7:0] rdata,
  input  logic [7:0] hw_status,
  input  logic [3:0] hw_event,     // pulses from the hardware: set IRQ bits
  output logic       en,           // CTRL.EN, to the hardware
  output logic [2:0] mode,         // CTRL.MODE, to the hardware
  output logic       irq           // some IRQ bit is set
);
  logic [3:0] irq_bits;
  logic [7:0] scratch;
  logic [3:0] a;
`ifdef BUG_DECODE
  assign a = {2'b00, addr[1:0]};                  // upper address bits ignored
`else
  assign a = addr;
`endif
  wire wr_ctrl = we && a == 4'h0, wr_irq = we && a == 4'h2, wr_scr = we && a == 4'h3;

  always_ff @(posedge clk) begin
    if (rst) begin
      en <= 0; mode <= 0; irq_bits <= 0;
`ifdef BUG_RESET
      scratch <= 8'h5A;
`else
      scratch <= 8'hA5;
`endif
    end else begin
      if (wr_ctrl) begin en <= wdata[0]; mode <= wdata[3:1]; end
      if (wr_scr)  scratch <= wdata;
`ifdef BUG_W1C
      irq_bits <= (wr_irq ? wdata[3:0] : irq_bits) | hw_event;       // written like a normal register
`else
      irq_bits <= (irq_bits & ~(wr_irq ? wdata[3:0] : 4'h0)) | hw_event;  // a hardware set wins
`endif
    end
  end

  always_comb
    case (a)
      4'h0:    rdata = {4'h0, mode, en};
      4'h1:    rdata = hw_status;
      4'h2:    rdata = {4'h0, irq_bits};
      4'h3:    rdata = scratch;
      default: rdata = 8'h00;
    endcase
  assign irq = |irq_bits;
endmodule
