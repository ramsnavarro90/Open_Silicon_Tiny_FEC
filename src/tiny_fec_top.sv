

module tiny_fec_top #(
    parameter int WIDTH = 4,
    parameter int DEPTH = 4
  ) (
    input  logic              clk,  // System clock
    input  logic              rst_n,// System reset, active low

    input  logic [WIDTH-1:0]  edi,  // Encoder data input
    input  logic              esi,  // Encoder shift input
    output logic [WIDTH-1:0]  edo,  // Encoder data output
    output logic              eso,  // Encoder shift output

    input  logic [WIDTH-1:0]  ddi,  // Decoder data input
    input  logic              dsi,  // Decoder shift input
    output logic [WIDTH-1:0]  ddo,  // Decoder data output
    output logic              dso,  // Decoder shift output

    input  logic              lbd // Loopback disable
  );

  logic [WIDTH-1:0]  lb_data;
  logic              lb_shift;
  logic [WIDTH:0]    lb_bus;
  wire               lb_en;

  // Encoder engine
  // TODO: remove these two lines when encoder_engine is enabled
  assign edo = '0;
  assign eso = 1'b0;
//   encoder_engine #(
//     .WIDTH          (WIDTH),
//     .DEPTH          (DEPTH)
//   ) encoder_engine_i (
//     .clk            (clk),
//     .rst_n          (rst_n),
//     .edi            (edi),
//     .esi            (esi),
//     .edo            (edo),
//     .eso            (eso)
//   );
  
  // Loopback control and mux
  `ifdef SYNTHESIS
    assign lb_en = ~lbd;
  `else
    assign lb_en = (lbd === 1'b1) ? 1'b0 : 1'b1;
  `endif

  data_mux #(
    .WIDTH          (WIDTH+1),
    .DEPTH          (2)
  ) loopback_mux_i (
    .data_in        ({{edi, esi}, {ddi, dsi}}),
    .sel            (lb_en),
    .data_out       (lb_bus)
  );

  assign lb_data  = lb_bus[WIDTH:1];
  assign lb_shift = lb_bus[0];

  // Decoder engine
  decoder_engine #(
    .WIDTH          (WIDTH),
    .DEPTH          (DEPTH)
  ) decoder_engine_i (
    .clk            (clk),
    .rst_n          (rst_n),
    .ddi            (lb_data),
    .dsi            (lb_shift),
    .ddo            (ddo),
    .dso            (dso)
  );

endmodule