
// Data buffer module
module data_buffer #(
  parameter int WIDTH = 4,
  parameter int DEPTH = 4
) (
  input  logic                          clk,
  input  logic                          rst_n,
  input  logic [WIDTH-1:0]              data_in,
  input  logic                          en,
  //output logic [WIDTH-1:0][DEPTH-1:0]   data_out
  output logic [DEPTH-1:0][WIDTH-1:0]   data_out
);

  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin
      for (int i = 0; i < DEPTH; i++) begin
        data_out[i] <= {WIDTH{1'b0}};
      end
    end else if (en) begin
      data_out <= {data_out[DEPTH-2:0], data_in};
    end
  end

endmodule

// Data multiplexer module
module  data_mux #(
  parameter int WIDTH = 4,
  parameter int DEPTH = 4,
  localparam int SEL_W = (DEPTH > 1) ? $clog2(DEPTH) : 1
) (
  input  logic [DEPTH-1:0][WIDTH-1:0] data_in,
  input  logic [SEL_W-1:0]            sel,
  output logic [WIDTH-1:0]            data_out
);

  assign data_out = data_in[sel];

endmodule
