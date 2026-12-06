// unlock: a debug-port unlock block (made-up teaching design for Lesson 4).
// The port opens the cycle after three key words arrive on three consecutive cycles:
// K0, then K1, then K2. A factory test pin also opens it. RELOCK closes it again.
//   cmd: 2'b00 idle, 2'b01 key word on `key` this cycle, 2'b10 relock, 2'b11 reserved (never sent)
// Lesson 4 plants two bugs, switched on with -D TYPO and -D LOOSE.
module unlock (
  input  logic        clk,
  input  logic        rst,        // active-high reset
  input  logic [1:0]  cmd,
  input  logic [15:0] key,
  input  logic        test_mode,  // factory test pin: opens the port at once
  output logic        unlocked
);
  localparam logic [1:0]  KEY = 2'b01, RELOCK = 2'b10;
  localparam logic [15:0] K0 = 16'hCAFE, K2 = 16'hF00D;
`ifdef TYPO
  localparam logic [15:0] K1 = 16'h0024;   // bug: the two digits are swapped (the spec says 0042)
`else
  localparam logic [15:0] K1 = 16'h0042;
`endif
  logic [15:0] w1, w0;   // the two previous words: w1 is the older one
  logic [1:0]  v;        // were they key words?
  logic        third_ok;
`ifdef LOOSE
  assign third_ok = key[7:0] == K2[7:0];   // bug: only the low byte of the third word is compared
`else
  assign third_ok = key == K2;
`endif
  always_ff @(posedge clk) begin
    if (rst) begin
      v <= 2'b00; w0 <= '0; w1 <= '0; unlocked <= 1'b0;
    end else begin
      v  <= {v[0], cmd == KEY};
      w1 <= w0;
      w0 <= key;
      if (test_mode)           unlocked <= 1'b1;
      else if (cmd == RELOCK)  unlocked <= 1'b0;
      else if (cmd == KEY && v == 2'b11 && w1 == K0 && w0 == K1 && third_ok) unlocked <= 1'b1;
    end
  end
endmodule
