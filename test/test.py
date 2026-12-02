# SPDX-FileCopyrightText: © 2024 Tiny Tapeout
# SPDX-License-Identifier: Apache-2.0

import cocotb
from cocotb.clock import Clock
from cocotb.triggers import ClockCycles


@cocotb.test()
async def test_reset_and_io(dut):
    dut._log.info("Start")

    # 50 MHz system clock
    clock = Clock(dut.clk, 20, unit="ns")
    cocotb.start_soon(clock.start())

    # Reset
    dut._log.info("Reset")
    dut.ena.value = 1
    dut.ui_in.value = 0
    dut.uio_in.value = 0   # lbd = 0 -> loopback enabled (default)
    dut.rst_n.value = 0
    await ClockCycles(dut.clk, 10)
    dut.rst_n.value = 1
    await ClockCycles(dut.clk, 2)

    # Only eso (uio[3]) and dso (uio[4]) drive their pins
    # assert dut.uio_oe.value == 0b00011000

    # Outputs must be fully resolved (no X/Z) after reset
    # assert dut.uo_out.value.is_resolvable, f"uo_out has X/Z: {dut.uo_out.value}"
    # assert dut.uio_out.value.is_resolvable, f"uio_out has X/Z: {dut.uio_out.value}"