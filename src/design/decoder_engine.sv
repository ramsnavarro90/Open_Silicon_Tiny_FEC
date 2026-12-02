
module decoder_engine #(
    parameter int WIDTH = 4,
    parameter int DEPTH = 4
  ) (
    input  logic              clk,  // System clock
    input  logic              rst_n,// System reset, active low
    input  logic [WIDTH-1:0]  ddi,  // Decoder data input
    input  logic              dsi,  // Decoder shift input
    output logic [WIDTH-1:0]  ddo,  // Decoder data output
    output logic              dso   // Decoder shift output
  );

  logic                         en;
  logic [DEPTH-1:0][WIDTH-1:0]  data_dec;
  logic [DEPTH-1:0][WIDTH-1:0]  data_cor;
  logic [DEPTH+1:0][WIDTH-1:0]  data_out;
  logic [DEPTH+1:0][WIDTH-1:0]  data_mux;
  logic [WIDTH-1:0]             r;
  logic [DEPTH-1:0]             c;
  logic [1:0]                   cs;
  logic [$clog2(DEPTH+2)-1:0]   sel;
  
  // FSM
  decoder_fsm decoder_fsm_i (
    .clk            (clk),
    .rst_n          (rst_n),
    .dsi            (dsi),
    .en             (en),
    .dso            (dso),
    .sel            (sel)
  );

  // Register input data
  logic [WIDTH-1:0] ddi_reg;
  always_ff @(posedge clk or negedge rst_n) begin
    if(!rst_n)
      ddi_reg <= {WIDTH{1'b0}};
    else
      if(dsi) ddi_reg <= ddi;
      else ddi_reg <= ddi_reg;
  end

  // Data in buffer
  data_buffer #(
    .WIDTH          (WIDTH),
    .DEPTH          (DEPTH+$clog2(DEPTH))
  ) data_in_buffer_i (
    .clk            (clk),
    .rst_n          (rst_n),
    .data_in        (ddi_reg),
    .en             (en),
    .data_out       (data_out)
  );

  // Wire assignments for data_dec
  assign data_dec[0] = data_out[5];
  assign data_dec[1] = data_out[4];
  assign data_dec[2] = data_out[3];
  assign data_dec[3] = data_out[2];
  assign r = data_out[1];
  assign c = data_out[0];

  // 16-bit Decoder
  decoder #(
    .WIDTH          (WIDTH),
    .DEPTH          (WIDTH)
  ) decoder_i (
    .data_in        (data_dec),
    .row_parity     (r),
    .col_parity     (c),
    .data_corrected (data_cor), // 
    .err_status     (cs)
  );
  
  // Data mux assignments
  assign data_mux[0] = {WIDTH{1'b0}};
  assign data_mux[1] = data_cor[0];
  assign data_mux[2] = data_cor[1];
  assign data_mux[3] = data_cor[2];
  assign data_mux[4] = data_cor[3];
  assign data_mux[5] = cs;

  // Data out mux
  data_mux #(
    .WIDTH          (WIDTH),
    .DEPTH          (DEPTH+2)
  ) data_out_mux_i (
    .data_in        (data_mux),
    .sel            (sel),
    .data_out       (ddo)
  );

endmodule