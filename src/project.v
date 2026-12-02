/*
 * Copyright (c) 2024 Your Name
 * SPDX-License-Identifier: Apache-2.0
 */

`default_nettype none
`include "design/design.sv"

module tt_um_tiny_fec (
    input  wire [7:0] ui_in,    // Dedicated inputs
    output wire [7:0] uo_out,   // Dedicated outputs
    input  wire [7:0] uio_in,   // IOs: Input path
    output wire [7:0] uio_out,  // IOs: Output path
    output wire [7:0] uio_oe,   // IOs: Enable path (active high: 0=input, 1=output)
    input  wire       ena,      // always 1 when the design is powered, so you can ignore it
    input  wire       clk,      // clock
    input  wire       rst_n     // reset_n - low to reset
);

  // Encoder signals
  wire [3:0] edi;
  wire       esi;
  wire [3:0] edo;
  wire       eso;
  // Decoder signals
  wire [3:0] ddi;
  wire       dsi;
  wire [3:0] ddo;
  wire       dso;
  // Loopback control
  wire       lbd;
  
  // Assign IO for the tiny FEC module
  // Dedicated inputs: ui_in[3:0] = edi, ui_in[7:4] = ddi
  assign edi = ui_in[3:0];
  assign ddi = ui_in[7:4];

  // Dedicated outputs: uo_out[3:0] = edo, uo_out[7:4] = ddo
  assign uo_out = {ddo, edo};

  // Bidirectional IOs
  //   uio[0] = esi (in)    uio[3] = eso (out)
  //   uio[1] = dsi (in)    uio[4] = dso (out)
  //   uio[2] = lbd (in)    uio[7:5] = unused
  assign esi = uio_in[0];
  assign dsi = uio_in[1];
  assign lbd = uio_in[2];

  assign uio_out = {3'b000, dso, eso, 3'b000};
  assign uio_oe  = 8'b0001_1000;  // only eso and dso drive their pins

  // Instantiate the tiny FEC module
  tiny_fec_top #(
    .WIDTH          (WIDTH),
    .DEPTH          (DEPTH)
  ) tiny_fec_top_i (
    // System signals
    .clk            (clk),
    .rst_n          (rst_n),
    // Encoder signals
    .edi            (edi),
    .esi            (esi),
    .edo            (edo),
    .eso            (eso),
    // Decoder signals
    .ddi            (ddi),
    .dsi            (dsi),
    .ddo            (ddo),
    .dso            (dso),
    // Loopback control
    .lbd            (lbd)
  );

  // List all unused inputs to prevent warnings
  wire _unused = &{ena, clk, rst_n, 1'b0};

endmodule
