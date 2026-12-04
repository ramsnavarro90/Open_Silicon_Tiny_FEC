
module err_injection #(
    parameter int WIDTH = 4,
    parameter int DEPTH = 4
  ) (
    input  logic [WIDTH-1:0][DEPTH-1:0]   data_in,  // Data input from decoder
    output logic [WIDTH-1:0][DEPTH-1:0]   data_out, // Data output with error injected
    input  logic [3:0]                    err       // Error signal
  );

  logic en;
  logic [1:0]row_pos;

  // Assign error injection control signals
  assign en      = err[2];
  assign row_pos = err[1:0];

  // Error injection logic
  always_comb begin
    for (int i = 0; i < WIDTH; i++)
          for (int j = 0; j < DEPTH; j++)
            data_out[i][j] = data_in[i][j]; 

    casex ({en, row_pos})
      3'b100: data_out[0][0] = ~data_in[0][0];
      3'b101: data_out[1][0] = ~data_in[1][0];
      3'b110: data_out[2][0] = ~data_in[2][0];
      3'b111: data_out[3][0] = ~data_in[3][0];
      3'b0xx: data_out = data_in; // No error injection
    endcase
  end
  
endmodule
