`timescale 1ns/1ps

module tb_uart_rx_error;

    reg clk;
    reg rst_n;
    reg rx;

    wire [7:0] data_out;
    wire data_valid;
    wire framing_error;

    integer bit_num;
    integer errors = 0;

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

    // Send frame with invalid stop bit
    task send_bad_frame(input [7:0] data);
    begin

        @(negedge clk);
        rx = 0;

        // Send data bits
        #(BIT_PERIOD);

        for (bit_num = 0; bit_num < 8;
             bit_num = bit_num + 1)
        begin
            rx = data[bit_num];
            #(BIT_PERIOD);
        end

        // Invalid stop bit
        rx = 0;

        wait(framing_error === 1'b1);
        #1;

        if (framing_error === 1'b1)
            $display("PASS: Framing error detected");
        else begin
            $display("FAIL: Framing error missing");
            errors = errors + 1;
        end

        if (data_valid === 1'b0)
            $display("PASS: Invalid frame rejected");
        else begin
            $display("FAIL: Invalid frame accepted");
            errors = errors + 1;
        end

        rx = 1;

        #(BIT_PERIOD * 2);

    end
    endtask

    initial
    begin

        $dumpfile("simulation/uart_rx_error.vcd");
        $dumpvars(0, tb_uart_rx_error);

        clk = 0;
        rst_n = 0;
        rx = 1;

        #100;
        rst_n = 1;

        #(BIT_PERIOD);

        $display("Testing invalid UART frame");

        send_bad_frame(8'hA5);

        if (errors == 0)
            $display("ALL FRAMING ERROR TESTS PASSED");
        else
            $display("TEST FAILED: %0d errors", errors);

        $finish;
    end

    initial
    begin
        #2000000;
        $display("TIMEOUT");
        $finish;
    end

endmodule