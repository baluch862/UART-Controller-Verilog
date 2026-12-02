# UART Controller – Verification Report

## 1. Objective
To verify the UART transmitter, receiver, baud generator, and integrated UART loopback functionality.

## 2. Verification Environment
- Simulator: Verilator 5.032
- Additional simulator: Icarus Verilog
- Language: Verilog/SystemVerilog
- Operating environment: Ubuntu on WSL
- Clock frequency: 50 MHz
- Baud rate: 9600 bps

## 3. Verification Activities

| Test | Verification objective | Previously recorded result |
|---|---|---|
| Baud generator | Verify baud tick interval | PASS |
| UART TX | Verify serial transmission | PASS |
| UART RX | Verify serial reception | PASS |
| Loopback | Verify TX-to-RX data transfer | PASS |
| Framing error | Verify invalid stop-bit detection | PASS |
| Robustness | Verify false-start rejection and reception | PASS |
| Reset recovery | Verify recovery after reset during a frame | PASS |
| Randomized loopback | Verify multiple randomized data values | PASS |

## 4. Loopback Test Results

| Test data | Expected RX data | Result |
|---|---|---|
| 0x55 | 0x55 | PASS |
| 0xA3 | 0xA3 | PASS |
| 0x00 | 0x00 | PASS |
| 0xFF | 0xFF | PASS |

Total loopback tests: 4
Failed loopback tests: 0

## 5. SystemVerilog Assertions
An assertion checks that the TX output remains HIGH during reset.

The assertion was included in the Verilator loopback simulation and did not report a failure.

## 6. Functional Coverage
The testbench uses manually implemented counters for five categories:

| Coverage category | Covered |
|---|---:|
| Zero data | Yes |
| All ones | Yes |
| Alternating data | Yes |
| Mixed data | Yes |
| Reset condition | Yes |

Functional coverage: 5/5 defined categories (100%).

This percentage applies only to the explicitly defined categories.

## 7. Verilator Code Coverage
Code coverage instrumentation was enabled using the Verilator --coverage option.

Generated files:
- coverage.dat
- coverage.info
- coverage_annotated/

The annotated files identify coverage information for the RTL and testbench sources. The merged RTL line coverage is 94.21%, as detailed in Section 9.

## 8. Conclusion
The UART controller completed the previously recorded unit, integration, robustness, reset, and randomized verification tests successfully. The loopback test passed all four data cases. SVA and coverage instrumentation were also included in the verification environment.

## 9. Final RTL Line Coverage

Coverage was merged from the loopback and edge-case simulation runs.

| Metric | Result |
|---|---:|
| Covered RTL lines | 179 |
| Total RTL lines | 190 |
| RTL line coverage | 94.21% |

### Uncovered RTL Lines Analysis

- uart_rx.v, lines 157–160: Default FSM recovery branch.
- uart_tx.v, lines 113–118: Default FSM recovery branch.
- uart_system_top.v, line 19: Output port declaration.

The RX and TX default branches are not reached during normal operation because all four binary FSM encodings are assigned to valid states. These branches require deliberate illegal-state fault injection for verification.

The output port declaration is not executable logic.

The reported 94.21% is RTL line coverage from the merged simulation coverage data. It is not branch coverage or toggle coverage.

## 10. Additional Edge-Case Tests

| Test | Result |
|---|---|
| RX false-start rejection | PASS |
| RX framing-error detection | PASS |
| TX simultaneous start and baud tick | PASS |

All three additional edge-case tests passed.
