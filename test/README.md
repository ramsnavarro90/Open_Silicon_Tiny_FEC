# Testbench for Tiny-FEC

Cocotb testbench for the `tt_um_tiny_fec` Tiny Tapeout project: a 4x4 row/column parity FEC encoder and decoder with single-bit error correction, error injection and loopback.
It uses [cocotb](https://docs.cocotb.org/en/stable/) to drive the DUT and check the outputs. For more information, check the [website](https://tinytapeout.com/hdl/testing/).

## Setup

1. [Makefile](Makefile): `PROJECT_SOURCES` lists every file in `src/` (headers such as `defines.svh` are found through `-I ../src`):

   ```make
   PROJECT_SOURCES = project.v utils.sv err_injection.sv decoder.sv decoder_fsm.sv decoder_engine.sv \
                     encoder.sv encoder_fsm.sv encoder_engine.sv tiny_fec_top.sv
   ```

   If you add or rename a source file, update this list and `source_files` in `info.yaml`.

2. [tb.v](tb.v): the DUT instance is `tt_um_tiny_fec`.

## Pin mapping used by the tests

| Signal | Pin | Dir | Description |
|---|---|---|---|
| `edi[3:0]` | `ui_in[3:0]` | in | Encoder data in |
| `ddi[3:0]` | `ui_in[7:4]` | in | Decoder data in (external path) |
| `edo[3:0]` | `uo_out[3:0]` | out | Encoder data out |
| `ddo[3:0]` | `uo_out[7:4]` | out | Decoder data out |
| `esi` | `uio[0]` | in | Encoder shift in |
| `eso` | `uio[1]` | out | Encoder shift out |
| `dsi` | `uio[2]` | in | Decoder shift in |
| `dso` | `uio[3]` | out | Decoder shift out |
| `lbd` | `uio[4]` | in | Loopback disable (0 = loopback, default; 1 = external decoder input) |

Only `uio[1]` and `uio[3]` are driven by the design, so `uio_oe == 8'b0000_1010`.

## Protocol

- **Encoder input:** hold `esi` high for 5 consecutive cycles, one 4-bit word on `edi` per cycle: 4 data words (rows 0 to 3) followed by an error-injection word `err`.
  - `err[2]` = enable, `err[1:0]` = row index. When enabled, bit 0 of that row is flipped. `err = 0` injects nothing.
- **Encoder output:** `eso` is high for 6 cycles while `edo` carries the 4 rows (with the injected error), the row parity word and the column parity word. Parity is computed on the original data, before injection.
- **Decoder output:** with loopback enabled, `dso` is high for 4 cycles while `ddo` carries the 4 decoded rows. A single-bit error in the data is corrected.

Example (`err = 5`, i.e. flip bit 0 of row 1): input `9, 7, 6, 0, 5` gives `edo = 9, 6, 6, 0, 2, 8` and `ddo = 9, 7, 6, 0`.

## Test plan

- Reset: outputs are resolved (no X/Z) and `uio_oe` is as expected.
- Encoder: data rows, row parity and column parity for several input patterns.
- Error injection: each row index (`err = 4..7`) flips the expected bit.
- Loopback (`lbd = 0`): decoder output equals the original data with and without injected errors.
- External path (`lbd = 1`): decoder takes its input from `ddi`/`dsi`.

Keep this list in sync with [test.py](test.py).

## How to run

To run the RTL simulation:

```sh
make -B
```

To run gate-level simulation, first harden your project and copy `../runs/wokwi/results/final/verilog/gl/tt_um_tiny_fec.v` to `gate_level_netlist.v`.

Then run:

```sh
make -B GATES=yes
```

If you wish to save the waveform in VCD format instead of FST format, edit tb.v to use `$dumpfile("tb.vcd");` and then run:

```sh
make -B FST=
```

This will generate `tb.vcd` instead of `tb.fst`.

## How to view the waveform file

Using GTKWave

```sh
gtkwave tb.fst tb.gtkw
```

Using Surfer

```sh
surfer tb.fst
```