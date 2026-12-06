// Properties for unlock (connected to the design by unlock_formal.sv).
// The spec's key: K0 = CAFE, K1 = 0042, K2 = F00D (hex).
module unlock_props (
  input logic        clk, rst,
  input logic [1:0]  cmd,
  input logic [15:0] key,
  input logic        test_mode,
  input logic        unlocked
);
  localparam logic [1:0]  IDLE = 2'b00, KEY = 2'b01, RELOCK = 2'b10;
  localparam logic [15:0] K0 = 16'hCAFE, K1 = 16'h0042, K2 = 16'hF00D;

  // Assumptions: what the environment promises.
  cmd_legal:     assume property (@(posedge clk) cmd != 2'b11);   // the reserved code is never sent
`ifndef NO_TM_ASSUME
  no_test_mode:  assume property (@(posedge clk) !test_mode);     // added after the first run
`endif

  // Covers first: can the normal things happen at all?
  locked_c:      cover property (@(posedge clk) disable iff (rst) !unlocked);
  unlocked_c:    cover property (@(posedge clk) disable iff (rst) unlocked);
  idle_c:        cover property (@(posedge clk) disable iff (rst) cmd == IDLE);
  key_c:         cover property (@(posedge clk) disable iff (rst) cmd == KEY);
  relock_c:      cover property (@(posedge clk) disable iff (rst) unlocked ##1 cmd == RELOCK ##1 !unlocked);

  // The right key opens the port ...
  sequence right_key;
    (cmd == KEY && key == K0) ##1 (cmd == KEY && key == K1) ##1 (cmd == KEY && key == K2);
  endsequence
  right_key_unlocks: assert property (@(posedge clk) disable iff (rst) right_key |=> unlocked);

  // ... and ONLY the right key opens it: one small assertion per word.
  only_w0: assert property (@(posedge clk) disable iff (rst) $rose(unlocked) |-> $past(cmd == KEY && key == K0, 3));
  only_w1: assert property (@(posedge clk) disable iff (rst) $rose(unlocked) |-> $past(cmd == KEY && key == K1, 2));
  only_w2: assert property (@(posedge clk) disable iff (rst) $rose(unlocked) |-> $past(cmd == KEY && key == K2, 1));
endmodule
