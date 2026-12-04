
module encoder_engine #(
    parameter int WIDTH = 4,
    parameter int DEPTH = 4
  ) (
    input  logic              clk,  // System clock
    input  logic              rst_n,// System reset, active low
    input  logic [WIDTH-1:0]  edi,  // Encoder data input
    input  logic              esi,  // Encoder shift input
    output logic [WIDTH-1:0]  edo,  // Encoder data output
    output logic              eso   // Encoder shift output
  );

  logic                         en;
  logic [DEPTH-1:0][WIDTH-1:0]  data_enc;
  logic [DEPTH-1:0][WIDTH-1:0]  data_err;
  logic [DEPTH+1:0][WIDTH-1:0]  data_out;
  logic [DEPTH+2:0][WIDTH-1:0]  data_mux;
  logic [WIDTH-1:0]             r;
  logic [DEPTH-1:0]             c;
  logic [WIDTH-1:0]             err;
  logic [$clog2(DEPTH+2)-1:0]   sel;

  // FSM
  encoder_fsm encoder_fsm_i (
    .clk            (clk),
    .rst_n          (rst_n),
    .esi            (esi),
    .en             (en),
    .eso            (eso),
    .sel            (sel)
  );

  // Register input data
  logic [WIDTH-1:0] edi_reg;
  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      edi_reg <= {WIDTH{1'b0}};
    else
      if(esi) edi_reg <= edi;
      else edi_reg <= edi_reg;
  end

  // Data in buffer
  data_buffer #(
    .WIDTH          (WIDTH),
    .DEPTH          (DEPTH+1)
  ) data_in_buffer_i (
    .clk            (clk),
    .rst_n          (rst_n),
    .data_in        (edi_reg),
    .en             (en),
    .data_out       (data_out)
  );

  // Wire assignments for data_enc
  assign data_enc[0] = data_out[4];
  assign data_enc[1] = data_out[3];
  assign data_enc[2] = data_out[2];
  assign data_enc[3] = data_out[1];
  assign err         = data_out[0];

  // 16-bit Encoder
  encoder #(
    .WIDTH          (WIDTH),
    .DEPTH          (DEPTH)
  ) encoder_i (
    .data_in        (data_enc),
    .row_parity     (r),
    .col_parity     (c)
  );

  // Error injection
  err_injection #(
    .WIDTH          (WIDTH),
    .DEPTH          (DEPTH)
  ) err_injection_i (
    .err            (err),
    .data_in        (data_enc),
    .data_out       (data_err)
  );

  // Data mux assignments
   assign data_mux[0] = {WIDTH{1'b0}};
   assign data_mux[1] = data_err[0];
   assign data_mux[2] = data_err[1];
   assign data_mux[3] = data_err[2];
   assign data_mux[4] = data_err[3];
   assign data_mux[5] = r;
   assign data_mux[6] = c;

  // Data out mux
  data_mux #(
    .WIDTH          (WIDTH),
    .DEPTH          (DEPTH+3)
  ) data_out_mux_i (
    .data_in        (data_mux),
    .sel            (sel),
    .data_out       (edo)
  );


endmodule
