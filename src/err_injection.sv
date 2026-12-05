
module err_injection #(
    parameter int WIDTH = 4,
    parameter int DEPTH = 4
  ) (
    input  logic [DEPTH-1:0][WIDTH-1:0] data_in,  // Data input from decoder
    output logic [DEPTH-1:0][WIDTH-1:0] data_out, // Data output with error injected
    input  logic [3:0]                  err       // err[2] = enable, err[1:0] = row
  );

  logic en;
  logic [1:0]row_pos;
  logic [DEPTH-1:0] flip;  // One-hot row select, gated by en

  // Assign error injection control signals
  assign en      = err[2];
  assign row_pos = err[1:0];

  // Error injection logic
  genvar gr, gc;
  generate
    for (gr = 0; gr < DEPTH; gr = gr + 1) begin : gen_row
      // One-hot enable for this row
      assign flip[gr] = en && (row_pos == gr);

      for (gc = 0; gc < WIDTH; gc = gc + 1) begin : gen_col
        if (gc == 0) begin : gen_flip
          // Bit 0 of each row is the injectable bit: data ^ enable
          assign data_out[gr][gc] = data_in[gr][gc] ^ flip[gr];
        end else begin : gen_pass
          assign data_out[gr][gc] = data_in[gr][gc];
        end
      end
    end
  endgenerate
  
endmodule
