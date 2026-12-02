`timescale 1ns/1ps

module tb_uart_rx;

    reg clk;
    reg rst_n;
    reg rx;

    wire [7:0] data_out;
    wire data_valid;
    wire framing_error;

    integer errors = 0;
    integer bit_num;

    localparam CLK_PERIOD = 20;
    localparam BIT_PERIOD = 104160;

    // Device Under Test
    uart_rx DUT (
        .clk(clk),
        .rst_n(rst_n),
        .rx(rx),
        .data_out(data_out),
        .data_valid(data_valid),
        .framing_error(framing_error)
    );

    // 50 MHz clock
    always #(CLK_PERIOD/2) clk = ~clk;

    // Send one UART frame
    task send_byte(input [7:0] data);
    begin
        // Start bit
        @(negedge clk);
        rx = 0;

        #(BIT_PERIOD);

        // Send 8 data bits, LSB first
        for (bit_num = 0; bit_num < 8;
             bit_num = bit_num + 1)
        begin
            rx = data[bit_num];
            #(BIT_PERIOD);
        end

        // Stop bit
        rx = 1;

        // Wait for receiver completion
        wait(data_valid == 1'b1);
        #1;

        if (data_out === data) begin
            $display("PASS: Received Data = %h", data_out);
        end
        else begin
            $display("FAIL: Expected = %h, Received = %h",
                     data, data_out);
            errors = errors + 1;
        end

        if (framing_error !== 1'b0) begin
            $display("FAIL: Unexpected framing error");
            errors = errors + 1;
        end

        // Allow receiver to finish stop bit
        #(BIT_PERIOD/2);

    end
    endtask

    // Main test
    initial
    begin
        $dumpfile("simulation/uart_rx.vcd");
        $dumpvars(0, tb_uart_rx);

        clk = 0;
        rst_n = 0;
        rx = 1;

        // Reset
        #100;
        rst_n = 1;

        // Idle time
        #(BIT_PERIOD);

        // Test 1
        $display("TEST 1: Sending 0x55");
        send_byte(8'h55);

        // Test 2
        $display("TEST 2: Sending 0xA3");
        send_byte(8'hA3);

        // Final result
        if (errors == 0)
            $display("ALL UART RX TESTS PASSED");
        else
            $display("UART RX FAILED: %0d errors", errors);

        $finish;
    end

    // Timeout
    initial
    begin
        #3000000;
        $display("ERROR: Simulation timeout");
        $finish;
    end

endmodule