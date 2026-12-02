`timescale 1ns/1ps

module tb_uart_rx_reset;

    reg clk;
    reg rst_n;
    reg rx;

    wire [7:0] data_out;
    wire data_valid;
    wire framing_error;

    integer errors = 0;
    integer j;

    reg [7:0] partial_data;

    localparam BIT_PERIOD = 104160;

    uart_rx DUT (
        .clk(clk),
        .rst_n(rst_n),
        .rx(rx),
        .data_out(data_out),
        .data_valid(data_valid),
        .framing_error(framing_error)
    );

    always #10 clk = ~clk;

    // Send a complete valid frame
    task send_byte(input [7:0] data);

        integer k;

    begin
        @(negedge clk);
        rx = 0;

        #(BIT_PERIOD);

        for (k = 0; k < 8; k = k + 1)
        begin
            rx = data[k];
            #(BIT_PERIOD);
        end

        rx = 1;

        wait(data_valid === 1'b1);
        #1;

        if (data_out === data &&
            framing_error === 1'b0)
        begin
            $display("PASS: Data received = %h", data_out);
        end
        else
        begin
            $display("FAIL: Data reception");
            errors = errors + 1;
        end

        #(BIT_PERIOD);

    end
    endtask

    initial
    begin

        $dumpfile("simulation/uart_rx_reset.vcd");
        $dumpvars(0, tb_uart_rx_reset);

        clk = 0;
        rst_n = 0;
        rx = 1;

        partial_data = 8'hA5;

        #100;
        rst_n = 1;

        #(BIT_PERIOD);

        // Begin incomplete frame
        $display("TEST 1: Reset during reception");

        @(negedge clk);
        rx = 0;

        #(BIT_PERIOD);

        for (j = 0; j < 3; j = j + 1)
        begin
            rx = partial_data[j];
            #(BIT_PERIOD);
        end

        // Apply reset during reception
        @(negedge clk);
        rst_n = 0;
        rx = 1;

        #1;

        if (data_out === 8'h00 &&
            data_valid === 1'b0 &&
            framing_error === 1'b0)
        begin
            $display("PASS: Receiver reset correctly");
        end
        else
        begin
            $display("FAIL: Reset behavior");
            errors = errors + 1;
        end

        // Release reset
        repeat(2) @(negedge clk);
        rst_n = 1;

        #(BIT_PERIOD);

        // Check recovery
        $display("TEST 2: Receive data after reset");

        send_byte(8'hC3);

        if (errors == 0)
            $display("ALL RESET TESTS PASSED");
        else
            $display("RESET TESTS FAILED: %0d errors", errors);

        $finish;

    end

    initial
    begin
        #2000000;
        $display("TIMEOUT");
        $finish;
    end

endmodule