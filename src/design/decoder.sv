
module decoder  #(
    parameter int WIDTH = 4,
    parameter int DEPTH = 4
  ) (
  input  logic [WIDTH-1:0][DEPTH-1:0] data_in,
  input  logic [DEPTH-1:0]            row_parity,
  input  logic [WIDTH-1:0]            col_parity,
  output logic [WIDTH-1:0][DEPTH-1:0] data_corrected,
  output logic [1:0]                  err_status
  );
  
  logic                        calc_total_parity;
  logic [$clog2(DEPTH)-1:0]    error_row;
  logic [$clog2(WIDTH)-1:0]    error_col;
  logic [DEPTH-1:0]            calc_row_parity;
  logic [WIDTH-1:0]            calc_col_parity;
  logic                        error_detected;
  logic                        error_corrected;

  assign err_status = {error_detected, error_corrected};
  
  // Row parity calculation
  genvar cri;
  generate
    for (cri = 0; cri < DEPTH; cri = cri + 1) begin : gen_calc_row_parity
      assign calc_row_parity[cri] = ^data_in[cri];
    end
  endgenerate

  // Column parity calculation
  genvar crj, cri2;
  generate
    for (crj = 0; crj < WIDTH; crj = crj + 1) begin : gen_calc_col_parity
      wire [DEPTH-1:0] calc_col_bits;
      for (cri2 = 0; cri2 < DEPTH; cri2 = cri2 + 1) begin : gen_calc_col_bits
        assign calc_col_bits[cri2] = data_in[cri2][crj];
      end
      assign calc_col_parity[crj] = ^calc_col_bits;
    end
  endgenerate

  // Total parity bit is the XOR of all row and column parities
  assign calc_total_parity = ^row_parity ^ ^col_parity;

  // Parity mismatch detection
  logic row_error_found, col_error_found;
  assign row_error_found = (row_parity != calc_row_parity);
  assign col_error_found = (col_parity != calc_col_parity);
  assign error_detected  = row_error_found || col_error_found || (calc_total_parity);

    // Erroneous bit location (single-error case)
  logic correct_en;

  always_comb begin: error_locate
    error_row = '0;
    error_col = '0;
    for (int i = 0; i < DEPTH; i++)
      if (row_parity[i] != calc_row_parity[i])
        error_row = i;

    for (int j = 0; j < WIDTH; j++)
      if (col_parity[j] != calc_col_parity[j])
        error_col = j;
  end

  // Correct only when row/column parities are consistent with each other
  assign correct_en      = !calc_total_parity && (row_error_found || col_error_found);
  assign error_corrected = correct_en;

  // Flip the bit at (error_row, error_col), all indices are constants here
  genvar gr, gc;
  generate
    for (gr = 0; gr < DEPTH; gr = gr + 1) begin : gen_corr_row
      for (gc = 0; gc < WIDTH; gc = gc + 1) begin : gen_corr_col
        assign data_corrected[gr][gc] = data_in[gr][gc] ^
               (correct_en && (error_row == gr) && (error_col == gc));
      end
    end
  endgenerate

endmodule
