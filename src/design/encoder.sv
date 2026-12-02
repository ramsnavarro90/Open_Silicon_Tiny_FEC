
module encoder # (
    parameter int WIDTH = 4,
    parameter int DEPTH = 4
)(
  input  logic [WIDTH-1:0][DEPTH-1:0]   data_in,
  output logic [DEPTH-1:0]              row_parity,
  output logic [WIDTH-1:0]              col_parity
);
  
  // Parity calculation for rows
  genvar ri;
  generate
    for (ri = 0; ri < DEPTH; ri = ri + 1) begin : gen_row_parity
      assign row_parity[ri] = ^data_in[ri];
    end
  endgenerate

  // Parity calculation for columns
  genvar rj, ri2;
  generate
    for (rj = 0; rj < WIDTH; rj = rj + 1) begin : gen_col_parity
      wire [DEPTH-1:0] col_bits;
      for (ri2 = 0; ri2 < DEPTH; ri2 = ri2 + 1) begin : gen_col_bits
        assign col_bits[ri2] = data_in[ri2][rj];
      end
      assign col_parity[rj] = ^col_bits;
    end
  endgenerate
  
endmodule