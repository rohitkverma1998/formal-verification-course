// tcache: a toy 4-way cache lookup (made-up teaching design).
// Fill writes a tag into one way; lookup compares a tag against all four ways at once.
module tcache (
  input  logic       clk,
  input  logic       rst,
  input  logic       fill,          // write fill_tag into way fill_way
  input  logic [1:0] fill_way,
  input  logic [7:0] fill_tag,
  input  logic       flush,         // invalidate every line
  input  logic       lookup_valid,
  input  logic [7:0] lookup_tag,
  output logic [3:0] hit_vec,       // one bit per way
  output logic [3:0] line_valid,
  output logic [31:0] tags          // debug view of the four stored tags
);
  logic [7:0] tag [4];
  assign tags = {tag[3], tag[2], tag[1], tag[0]};

  always_ff @(posedge clk) begin
    if (rst || flush) line_valid <= '0;
    else if (fill) begin
      line_valid[fill_way] <= 1'b1;
      tag[fill_way]        <= fill_tag;
    end
  end

  for (genvar w = 0; w < 4; w++) begin : WAY
`ifdef BUG
    // planted bug: way 3 compares against way 2's tag
    if (w == 3) assign hit_vec[w] = lookup_valid && line_valid[w] && (tag[2] == lookup_tag);
    else        assign hit_vec[w] = lookup_valid && line_valid[w] && (tag[w] == lookup_tag);
`else
    assign hit_vec[w] = lookup_valid && line_valid[w] && (tag[w] == lookup_tag);
`endif
  end
endmodule
