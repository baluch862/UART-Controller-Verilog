`timescale 1ns/1ps

module tb_uart_loopback;

    reg clk;
    reg rst_n;
    reg tx_start;
    reg [7:0] tx_data;

    wire tx;
    wire tx_busy;
    wire tx_done;

    wire [7:0] rx_data;
    wire rx_valid;
    wire rx_framing_error;

    wire rx_line;
    assign rx_line = tx;

    integer errors = 0;
    integer tests = 0;

    // Functional coverage counters
    integer cov_zero = 0;
    integer cov_ones = 0;
    integer cov_alternating = 0;
    integer cov_mixed = 0;
    integer cov_reset = 0;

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
    always #(CLK_PERIOD/2) clk = ~clk;

    // Send and verify one byte
    task send_and_check(input [7:0] test_data);
    begin
        @(negedge clk);

        tx_data = test_data;
        tx_start = 1'b1;

        @(negedge clk);
        tx_start = 1'b0;

        wait(rx_valid === 1'b1);
        #1;

        tests = tests + 1;

        if ((rx_data === test_data) &&
            (rx_framing_error === 1'b0))
        begin
            $display("PASS: TX=%h RX=%h", test_data, rx_data);

            // Functional coverage sampling
            if (test_data == 8'h00)
                cov_zero = cov_zero + 1;
            else if (test_data == 8'hFF)
                cov_ones = cov_ones + 1;
            else if ((test_data == 8'h55) ||
                     (test_data == 8'hAA))
                cov_alternating = cov_alternating + 1;
            else
                cov_mixed = cov_mixed + 1;
        end
        else
        begin
            $display("FAIL: TX=%h RX=%h", test_data, rx_data);
            errors = errors + 1;
        end

        wait(tx_done === 1'b1);

        @(negedge clk);
        #(BIT_PERIOD);
    end
    endtask

    // Main test
    initial
    begin
        $dumpfile("simulation/uart_loopback.vcd");
        $dumpvars(0, tb_uart_loopback);

        clk = 0;
        rst_n = 0;
        tx_start = 0;
        tx_data = 0;

        cov_reset = 1;

        #100;
        rst_n = 1;

        #(BIT_PERIOD);

        $display("Starting UART Loopback Verification");

        send_and_check(8'h55);
        send_and_check(8'hA3);
        send_and_check(8'h00);
        send_and_check(8'hFF);

        // Functional coverage report
        $display("");
        $display("===== FUNCTIONAL COVERAGE REPORT =====");
        $display("Zero data       : %0d", cov_zero);
        $display("All ones        : %0d", cov_ones);
        $display("Alternating     : %0d", cov_alternating);
        $display("Mixed data      : %0d", cov_mixed);
        $display("Reset           : %0d", cov_reset);

        if ((cov_zero > 0) &&
            (cov_ones > 0) &&
            (cov_alternating > 0) &&
            (cov_mixed > 0) &&
            (cov_reset > 0))
        begin
            $display("FUNCTIONAL COVERAGE: 100%%");
        end
        else
        begin
            $display("FUNCTIONAL COVERAGE: INCOMPLETE");
        end

        if (errors == 0)
        begin
            $display("ALL LOOPBACK TESTS PASSED");
            $display("Total tests = %0d", tests);
        end
        else
        begin
            $display("LOOPBACK FAILED: %0d errors", errors);
        end

        $finish;
    end

    // Timeout protection
    initial
    begin
        #8000000;
        $display("ERROR: Simulation timeout");
        $finish;
    end

endmodule
