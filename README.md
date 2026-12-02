# UART Controller – RTL Design and Functional Verification

## 1. Project Overview
This project implements a UART (Universal Asynchronous Receiver Transmitter) controller using Verilog HDL.

The design supports serial data transmission and reception using configurable baud-rate timing.

## 2. Design Specifications
- Clock frequency: 50 MHz
- Baud rate: 9600 bps
- Clock cycles per bit: 5208
- Data width: 8 bits
- Data transmission: LSB first
- UART format: Start bit, 8 data bits, Stop bit

## 3. RTL Modules
| Module | Description |
|---|---|
| baud_generator.v | Generates baud-rate timing |
| uart_tx.v | UART transmitter |
| uart_rx.v | UART receiver |
| uart_system_top.v | Integrates UART TX and RX |

## 4. Verification
The project uses:
- Verilog testbenches
- Icarus Verilog
- Verilator
- SystemVerilog Assertions (SVA)
- Functional coverage counters
- Verilator code coverage

## 5. Verification Results
Previously executed tests include:
- Baud generator verification
- UART TX verification
- UART RX verification
- Loopback verification
- Framing error verification
- False-start and robustness verification
- Reset recovery verification
- Randomized loopback verification

All previously recorded tests passed.

## 6. Functional Coverage
Five manually defined functional coverage categories:
1. Zero data (00)
2. All ones (FF)
3. Alternating data (55/AA)
4. Mixed data
5. Reset condition

All five defined categories were covered in the loopback test.

Note: This is 100% coverage of the five manually defined categories, not 100% overall design coverage.

## 7. Code Coverage
Verilator code coverage instrumentation was enabled.
Coverage data and annotated source reports are stored in:
- reports/coverage.dat
- reports/coverage.info
- coverage_annotated/

## 8. Tools
- Verilog HDL
- SystemVerilog
- Icarus Verilog
- Verilator
- GCC
- GNU Make
- Ubuntu Linux (WSL)

## 9. Project Structure
- rtl/       : RTL design files
- testbench/ : Verification testbenches and assertions
- simulation/: Simulation outputs
- docs/      : Project documentation
- reports/   : Coverage and verification reports


## 10. Final RTL Coverage
- Covered RTL lines: 179
- Total RTL lines: 190
- RTL line coverage: 94.21%

Coverage was merged from loopback and edge-case simulations.
This is RTL line coverage, not branch or toggle coverage.

## 11. Additional Edge-Case Verification
- RX false-start rejection: PASS
- RX framing-error detection: PASS
- TX simultaneous start and baud tick: PASS

See reports/verification_report.md for detailed results.
