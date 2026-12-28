// xpipe: a 2-stage valid/data pipeline for Lesson 7 (X-propagation checking). Made-up teaching design.
// The data flops (d1, d2) have NO reset on purpose: common practice, they only matter when their valid
// bit is 1. A byte whose top bit is 1 is "poisoned": the sticky flag err must then turn on.
// tag numbers the bytes that leave (0, 1, 2, 3, 0, ...).
// Lesson 7 plants two X bugs: -D BUG_ERR (err looks at d1 without checking v1, so a junk byte can set it)
// and -D BUG_NORST (the tag counter has no reset, so the first tag is unknown).
module xpipe (
  input  logic       clk,
  input  logic       rst,         // active-high reset
  input  logic       in_valid,
  input  logic [7:0] in_data,     // only meaningful when in_valid = 1
  output logic       out_valid,
  output logic [7:0] out_data,
  output logic [1:0] tag,
  output logic       err
);
  logic       v1, v2;
  logic [7:0] d1, d2;

  always_ff @(posedge clk) begin                  // data path: no reset
    d1 <= in_data;
    d2 <= d1;
  end

  always_ff @(posedge clk) begin                  // control: reset
    if (rst) begin v1 <= 0; v2 <= 0; err <= 0; end
    else begin
      v1 <= in_valid;
      v2 <= v1;
`ifdef BUG_ERR
      if (d1[7]) err <= 1;                        // forgot to check v1: junk can set err
`else
      if (v1 && d1[7]) err <= 1;
`endif
    end
  end

`ifdef BUG_NORST
  always_ff @(posedge clk) if (v2) tag <= tag + 1;          // "software clears it later"
`else
  always_ff @(posedge clk) if (rst) tag <= 0; else if (v2) tag <= tag + 1;
`endif

  assign out_valid = v2;
  assign out_data  = d2;
endmodule
