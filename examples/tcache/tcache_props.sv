// Properties for tcache. "present" means: the looked-up tag sits in a valid line
// (computed from the design's own tag store, a white-box check).
module tcache_props (
  input logic        clk, rst, flush, lookup_valid,
  input logic [7:0]  lookup_tag,
  input logic [3:0]  hit_vec, line_valid,
  input logic [31:0] tags
);
  wire present = (line_valid[0] && tags[ 7: 0] == lookup_tag) || (line_valid[1] && tags[15: 8] == lookup_tag) ||
                 (line_valid[2] && tags[23:16] == lookup_tag) || (line_valid[3] && tags[31:24] == lookup_tag);

  // Lesson 1's worked assertion.
  cache_hit_when_present: assert property (@(posedge clk) disable iff (rst)
      lookup_valid && present && !flush |-> hit_vec != '0);

  // Lesson 1's worked cover: can every way become valid?
  for (genvar w = 0; w < 4; w++) begin : WAY
    way_valid_c: cover property (@(posedge clk) disable iff (rst) line_valid[w]);
  end
endmodule
