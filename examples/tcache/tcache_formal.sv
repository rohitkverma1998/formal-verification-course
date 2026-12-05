// Formal top for tcache: the design plus its properties, with every input left free.
module tcache_formal (input logic clk, rst, fill, flush, lookup_valid, input logic [1:0] fill_way,
                  input logic [7:0] fill_tag, lookup_tag);
  logic [3:0] hit_vec, line_valid; logic [31:0] tags;
  tcache dut (.clk(clk), .rst(rst), .fill(fill), .fill_way(fill_way), .fill_tag(fill_tag), .flush(flush),
              .lookup_valid(lookup_valid), .lookup_tag(lookup_tag), .hit_vec(hit_vec), .line_valid(line_valid), .tags(tags));
  tcache_props props (.clk(clk), .rst(rst), .flush(flush), .lookup_valid(lookup_valid), .lookup_tag(lookup_tag),
                      .hit_vec(hit_vec), .line_valid(line_valid), .tags(tags));
endmodule
