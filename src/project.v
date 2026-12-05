/*
 * Copyright (c) 2024 Your Name
 * SPDX-License-Identifier: Apache-2.0
 */

`default_nettype none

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

  // Bidirectional IOs (same order as info.yaml)
  //   uio[0] = esi (in)    uio[1] = eso (out)
  //   uio[2] = dsi (in)    uio[3] = dso (out)
  //   uio[4] = lbd (in)    uio[7:5] = unused
  assign esi = uio_in[0];
  assign dsi = uio_in[2];
  assign lbd = uio_in[4];

  assign uio_out = {3'b000, 1'b0, dso, 1'b0, eso, 1'b0};
  assign uio_oe  = 8'b0000_1010;  // only eso (uio[1]) and dso (uio[3]) drive their pins

  // Instantiate the tiny FEC module
  tiny_fec_top #(
    .WIDTH          (4),
    .DEPTH          (4)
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
  wire _unused = &{ena, uio_in[7:5], uio_in[3], uio_in[1], 1'b0};

endmodule
