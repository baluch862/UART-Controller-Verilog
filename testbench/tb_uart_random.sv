`timescale 1ns/1ps

module tb_uart_random;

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

    integer errors = 0;
    integer tests = 0;
    integer i;

    integer seed = 32'h12345678;

    integer zero_count = 0;
    integer ones_count = 0;
    integer alternating_count = 0;
    integer unique_count = 0;

    reg [7:0] random_data;
    reg [255:0] seen_data;

    localparam BIT_PERIOD = 104160;

    // Loopback connection
    assign rx_line = tx;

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

    // 50 MHz clock
    always #10 clk = ~clk;

    // Scoreboard task
    task send_and_check(input [7:0] test_data);
    begin

        @(negedge clk);

        tx_data = test_data;
        tx_start = 1'b1;

        @(negedge clk);

        tx_start = 1'b0;

        if (tx_busy !== 1'b1) begin
            $display("FAIL: TX busy signal");
            errors = errors + 1;
        end

        // Wait for reception
        wait(rx_valid === 1'b1);

        #1;

        tests = tests + 1;

        if ((rx_data === test_data) &&
            (rx_framing_error === 1'b0)) begin

            $display("PASS: TX=%h RX=%h",
                     test_data, rx_data);

        end
        else begin

            $display("FAIL: TX=%h RX=%h",
                     test_data, rx_data);

            errors = errors + 1;

        end

        // Coverage collection
        if (seen_data[test_data] == 1'b0) begin
            seen_data[test_data] = 1'b1;
            unique_count = unique_count + 1;
        end

        if (test_data == 8'h00)
            zero_count = zero_count + 1;

        if (test_data == 8'hFF)
            ones_count = ones_count + 1;

        if ((test_data == 8'h55) ||
            (test_data == 8'hAA))
            alternating_count = alternating_count + 1;

        // Wait for TX completion
        wait(tx_done === 1'b1);

        @(negedge clk);

    end
    endtask

    // Main test
    initial begin

        $dumpfile("simulation/uart_random.vcd");
        $dumpvars(0, tb_uart_random);

        clk = 0;
        rst_n = 0;
        tx_start = 0;
        tx_data = 0;
        seen_data = 256'b0;

        #100;
        rst_n = 1;

        #(BIT_PERIOD);

        $display("STARTING RANDOMIZED UART VERIFICATION");

        // Directed tests
        send_and_check(8'h00);
        send_and_check(8'hFF);
        send_and_check(8'h55);
        send_and_check(8'hAA);
        send_and_check(8'hA3);
        send_and_check(8'h3C);

        // Randomized tests
        for (i = 0; i < 20; i = i + 1) begin

            random_data = $urandom(seed);

            $display("Random Test %0d: Data = %h",
                     i + 1, random_data);

            send_and_check(random_data);

        end

        // Final report
        $display("--------------------------------");

        $display("TOTAL TESTS       : %0d", tests);
        $display("FAILED TESTS      : %0d", errors);
        $display("UNIQUE DATA       : %0d", unique_count);
        $display("ZERO DATA         : %0d", zero_count);
        $display("ALL-ONE DATA      : %0d", ones_count);
        $display("ALTERNATING DATA  : %0d", alternating_count);

        if (errors == 0)
            $display("ALL RANDOMIZED TESTS PASSED");
        else
            $display("RANDOMIZED TESTS FAILED");

        $finish;

    end

    // Timeout
    initial begin
        #50000000;
        $display("ERROR: SIMULATION TIMEOUT");
        $finish;
    end

endmodule