# Parameterized UART Transceiver & Loopback in Verilog

A modular, synthesizable Universal Asynchronous Receiver-Transmitter (`UART_tx` and `UART_rx`) connected in a top-level loopback architecture (`UART_top`), implemented in Verilog HDL and verified using Icarus Verilog on EDA Playground.

## Overview
This project implements standard **8N1** asynchronous serial communication (1 Start bit, 8 Data bits LSB-first, No parity, 1 Stop bit) using parameterized baud-rate timing (`clk_per_bit`). The receiver performs **mid-bit sampling** and start-bit glitch filtering to reliably reconstruct incoming serial frames without a shared clock wire.

## Repository Structure
* `UART_top.v` – Structural top-level loopback module connecting `tx_serial` to `rx_serial`
* `tb_UART_top.v` – Self-checking testbench verifying multi-byte loopback transmission

## Pin Description (`UART_top`)

| **Signal** | **Direction** | **Width** | **Description** |
| :--- | :--- | :--- | :--- |
| `clk` | Input | 1-bit | System clock (positive-edge triggered) |
| `rst` | Input | 1-bit | Active-high synchronous reset |
| `tx_start` | Input | 1-bit | Single-cycle trigger to start transmitting `tx_data` |
| `tx_data` | Input | 8-bit | Parallel byte to transmit |
| `tx_busy` | Output | 1-bit | High (`1`) while transmitter frame is active |
| `tx_done` | Output | 1-bit | Single-cycle pulse upon Stop bit completion |
| `rx_data` | Output | 8-bit | Reconstructed 8-bit parallel byte |
| `rx_done` | Output | 1-bit | Single-cycle pulse when valid byte is received |
| `serial_line` | Output | 1-bit | Internal loopback wire carrying serialized UART frames |

## Verification & Waveform
The self-checking testbench (`tb_UART_top.v`) transmitted three distinct bit patterns (`8'hA5`, `8'h3C`, and `8'hFF`) through the loopback interface and verified exact byte recovery (`rx_data == tx_data`) upon every `rx_done` pulse.

### Simulation Waveform
![UART Loopback Waveform](<img width="1350" height="305" alt="Waveform" src="https://github.com/user-attachments/assets/3d09fe7d-3db6-4545-a092-d47fc347d61f" />
)
