# UART Transmitter and Receiver — Verilog RTL

A Verilog RTL exercise implementing an asynchronous serial UART transmitter (TX) and receiver (RX), with an 8N1 frame format and a self-checking loopback testbench.

> **Verification status:** RTL and testbench sources are included. A simulator was not available in the authoring environment, so no simulation pass count, timing closure, FPGA resource count, or hardware deployment is claimed. Run the commands below before describing the testbench as passing.

## Features

- 8 data bits, no parity, 1 stop bit (8N1).
- Parameterized clock cycles per serial bit (`CLKS_PER_BIT`).
- Separate TX and RX finite-state machines.
- Least-significant-bit-first data ordering.
- RX start-bit midpoint validation to reject a false start.
- Two-register synchronizer for the asynchronous RX input.
- Status outputs: `tx_busy`, `tx_done`, `rx_valid`, and `framing_error`.
- Loopback testbench with five byte patterns and VCD waveform output.

## UART frame format

An idle UART line is logic 1. A frame contains a start bit (0), eight data bits (LSB first), and a stop bit (1). The testbench uses `CLKS_PER_BIT=16` as a simulation-friendly timing parameter; it represents clock cycles per bit, not a physical baud rate.

For a real baud rate: `CLKS_PER_BIT = f_clk / baud_rate`. TX and RX must use compatible timing.

## Repository structure

```text
UART/
├── rtl/uart_tx.v
├── rtl/uart_rx.v
├── tb/tb_uart_loopback.v
├── .gitignore
└── README.md
```

## Requirements and simulation

Install Icarus Verilog (`iverilog` and `vvp`), then run from the repository root:

```bash
iverilog -g2012 -Wall -o uart_sim rtl/uart_tx.v rtl/uart_rx.v tb/tb_uart_loopback.v
vvp uart_sim
```

The testbench sends `00`, `A5`, `3C`, `FF`, and `81` through TX and connects TX serial output directly to RX serial input. It prints a PASS/FAIL line per received byte and a final summary. The intended coverage is five byte round trips; the actual result must come from running the simulator.

The testbench writes `uart_loopback.vcd`. Inspect it with:

```bash
gtkwave uart_loopback.vcd
```

## Transmitter interface

| Signal | Direction | Description |
|---|---|---|
| `clk` | Input | System clock |
| `rst_n` | Input | Active-low asynchronous reset |
| `tx_start` | Input | Starts a frame when TX is idle |
| `tx_data[7:0]` | Input | Byte to transmit |
| `tx_serial` | Output | UART serial line |
| `tx_busy` | Output | High during a frame |
| `tx_done` | Output | One-clock completion pulse |

## Receiver interface

| Signal | Direction | Description |
|---|---|---|
| `clk` | Input | System clock |
| `rst_n` | Input | Active-low asynchronous reset |
| `rx_serial` | Input | Asynchronous UART serial input |
| `rx_data[7:0]` | Output | Last received byte |
| `rx_valid` | Output | One-clock pulse on a valid frame |
| `framing_error` | Output | One-clock pulse if stop bit is low |

## Design notes and limitations

- A two-flop synchronizer reduces metastability propagation risk; it does not eliminate metastability.
- The design uses clock cycles per bit as its timing parameter. For robust hardware use, derive counter widths from the parameter and add timing constraints for the intended clock and I/O.
- This is an RTL design and testbench, not a completed FPGA board implementation. No LUT, flip-flop, Fmax, or power figures are claimed.
- The provided loopback bench covers five byte patterns. It does not yet cover malformed start/stop bits, reset mid-frame, back-to-back frames at minimum gap, or randomized traffic.

## Suggested verification extensions

1. Add malformed stop-bit and false-start tests.
2. Assert reset during each FSM state.
3. Test consecutive frames and randomized data.
4. Add assertions for one-cycle status pulses and TX busy behavior.
5. Run synthesis with Yosys and report resource utilization for a named FPGA family.
6. Run static timing analysis with a real clock constraint before reporting maximum frequency.

## Resume-ready description

**UART Transmitter–Receiver RTL Design & Verification | Verilog HDL**
- Designed parameterized UART TX/RX modules using finite-state machines for 8N1 serial communication, including start-bit validation and asynchronous RX synchronization.
- Developed a self-checking loopback testbench covering five byte patterns, with waveform generation for functional debugging.

Only state that all tests pass after running the simulation and observing the final testbench result.
