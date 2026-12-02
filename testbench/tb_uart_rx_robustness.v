`timescale 1ns/1ps

module tb_uart_rx_robustness;

    reg clk;
    reg rst_n;
    reg rx;

    wire [7:0] data_out;
    wire data_valid;
    wire framing_error;

    integer errors = 0;
    integer tests = 0;

    localparam BIT_PERIOD = 104160;

    uart_rx DUT (
        .clk(clk),
        .rst_n(rst_n),
        .rx(rx),
        .data_out(data_out),
        .data_valid(data_valid),
        .framing_error(framing_error)
    );

    // 50 MHz clock
    always #10 clk = ~clk;

    // Generate short noise pulse
    task false_start_test;
    begin
        @(negedge clk);
        rx = 0;

        // Noise pulse: 10 clock cycles
        repeat(10) @(negedge clk);

        rx = 1;

        // Wait for receiver to reject false start
        #(BIT_PERIOD);

        tests = tests + 1;

        if (data_valid === 1'b0 &&
            framing_error === 1'b0)
        begin
            $display("PASS: False start rejected");
        end
        else
        begin
            $display("FAIL: False start detection");
            errors = errors + 1;
        end
    end
    endtask

    // Send valid UART data
    task send_byte(input [7:0] data);

        integer j;

    begin
        @(negedge clk);
        rx = 0;

        #(BIT_PERIOD);

        for (j = 0; j < 8; j = j + 1)
        begin
            rx = data[j];
            #(BIT_PERIOD);
        end

        rx = 1;

        wait(data_valid === 1'b1);
        #1;

        tests = tests + 1;

        if (data_out === data &&
            framing_error === 1'b0)
        begin
            $display("PASS: Received data = %h", data_out);
        end
        else
        begin
            $display("FAIL: Expected = %h, Received = %h",
                     data, data_out);

            errors = errors + 1;
        end

        #(BIT_PERIOD);

    end
    endtask

    // Main test
    initial
    begin
        $dumpfile("simulation/uart_rx_robustness.vcd");
        $dumpvars(0, tb_uart_rx_robustness);

        clk = 0;
        rst_n = 0;
        rx = 1;

        #100;
        rst_n = 1;

        #(BIT_PERIOD);

        $display("TEST 1: Short noise pulse");

        false_start_test();

        $display("TEST 2: Valid data after noise");

        send_byte(8'h3C);

        $display("TEST 3: Another valid data");

        send_byte(8'hA5);

        if (errors == 0)
        begin
            $display("ALL UART ROBUSTNESS TESTS PASSED");
            $display("Total tests = %0d", tests);
        end
        else
        begin
            $display("TESTS FAILED: %0d errors", errors);
        end

        $finish;
    end

    initial
    begin
        #3000000;
        $display("TIMEOUT");
        $finish;
    end

endmodule