//      // verilator_coverage annotation
        `timescale 1ns/1ps
        
        module tb_uart_loopback;
        
 510396     reg clk;
%000001     reg rst_n;
%000008     reg tx_start;
%000003     reg [7:0] tx_data;
        
 000021     wire tx;
%000008     wire tx_busy;
%000008     wire tx_done;
        
%000003     wire [7:0] rx_data;
%000008     wire rx_valid;
%000000     wire rx_framing_error;
        
 000021     wire rx_line;
            assign rx_line = tx;
        
%000001     integer errors = 0;
%000001     integer tests = 0;
        
            // Functional coverage counters
%000001     integer cov_zero = 0;
%000001     integer cov_ones = 0;
%000001     integer cov_alternating = 0;
%000001     integer cov_mixed = 0;
%000001     integer cov_reset = 0;
        
            localparam CLK_PERIOD = 20;
            localparam BIT_PERIOD = 104160;
        
            // DUT
            uart_system_top DUT (
                .clk(clk),
                .rst_n(rst_n),
                .tx_start(tx_start),
                .tx_data(tx_data),
                .rx(rx_line),
                .tx(tx),
                .tx_busy(tx_busy),
                .tx_done(tx_done),
                .rx_data(rx_data),
                .rx_valid(rx_valid),
                .rx_framing_error(rx_framing_error)
            );
        
            // Assertion checker
            uart_assertions ASSERT_CHECK (
                .clk(clk),
                .rst_n(rst_n),
                .tx(tx)
            );
        
            // 50 MHz clock
 510396     always #(CLK_PERIOD/2) clk = ~clk;
        
            // Send and verify one byte
%000004     task send_and_check(input [7:0] test_data);
%000004     begin
%000004         @(negedge clk);
        
%000004         tx_data = test_data;
%000004         tx_start = 1'b1;
        
%000004         @(negedge clk);
%000004         tx_start = 1'b0;
        
%000004         wait(rx_valid === 1'b1);
%000004         #1;
        
%000004         tests = tests + 1;
        
%000004         if ((rx_data === test_data) &&
                    (rx_framing_error === 1'b0))
%000004         begin
%000004             $display("PASS: TX=%h RX=%h", test_data, rx_data);
        
                    // Functional coverage sampling
%000001             if (test_data == 8'h00)
%000001                 cov_zero = cov_zero + 1;
%000001             else if (test_data == 8'hFF)
%000001                 cov_ones = cov_ones + 1;
%000001             else if ((test_data == 8'h55) ||
                             (test_data == 8'hAA))
%000001                 cov_alternating = cov_alternating + 1;
                    else
%000001                 cov_mixed = cov_mixed + 1;
                end
                else
%000000         begin
%000000             $display("FAIL: TX=%h RX=%h", test_data, rx_data);
%000000             errors = errors + 1;
                end
        
%000004         wait(tx_done === 1'b1);
        
%000004         @(negedge clk);
%000004         #(BIT_PERIOD);
            end
            endtask
        
            // Main test
%000001     initial
%000001     begin
%000001         $dumpfile("simulation/uart_loopback.vcd");
%000001         $dumpvars(0, tb_uart_loopback);
        
%000001         clk = 0;
%000001         rst_n = 0;
%000001         tx_start = 0;
%000001         tx_data = 0;
        
%000001         cov_reset = 1;
        
%000001         #100;
%000001         rst_n = 1;
        
%000001         #(BIT_PERIOD);
        
%000001         $display("Starting UART Loopback Verification");
        
%000001         send_and_check(8'h55);
%000001         send_and_check(8'hA3);
%000001         send_and_check(8'h00);
%000001         send_and_check(8'hFF);
        
                // Functional coverage report
%000001         $display("");
%000001         $display("===== FUNCTIONAL COVERAGE REPORT =====");
%000001         $display("Zero data       : %0d", cov_zero);
%000001         $display("All ones        : %0d", cov_ones);
%000001         $display("Alternating     : %0d", cov_alternating);
%000001         $display("Mixed data      : %0d", cov_mixed);
%000001         $display("Reset           : %0d", cov_reset);
        
%000001         if ((cov_zero > 0) &&
                    (cov_ones > 0) &&
                    (cov_alternating > 0) &&
                    (cov_mixed > 0) &&
                    (cov_reset > 0))
%000001         begin
%000001             $display("FUNCTIONAL COVERAGE: 100%%");
                end
                else
%000000         begin
%000000             $display("FUNCTIONAL COVERAGE: INCOMPLETE");
                end
        
%000001         if (errors == 0)
%000001         begin
%000001             $display("ALL LOOPBACK TESTS PASSED");
%000001             $display("Total tests = %0d", tests);
                end
                else
%000000         begin
%000000             $display("LOOPBACK FAILED: %0d errors", errors);
                end
        
%000001         $finish;
            end
        
            // Timeout protection
%000000     initial
%000000     begin
%000000         #8000000;
%000000         $display("ERROR: Simulation timeout");
%000000         $finish;
            end
        
        endmodule
        
