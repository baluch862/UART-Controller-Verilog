`timescale 1ns/1ps

module tb_uart_tx;

    reg clk;
    reg rst_n;
    reg baud_tick;
    reg start;
    reg [7:0] data_in;

    wire tx;
    wire busy;
    wire done;

    integer bit_num;
    integer errors = 0;

    // DUT instantiation
    uart_tx DUT (
        .clk(clk),
        .rst_n(rst_n),
        .baud_tick(baud_tick),
        .start(start),
        .data_in(data_in),
        .tx(tx),
        .busy(busy),
        .done(done)
    );

    // Clock generation
    always #5 clk = ~clk;

    // Generate one baud tick
    task pulse_baud_tick;
    begin
        @(negedge clk);
        baud_tick = 1;

        @(negedge clk);
        baud_tick = 0;

        #1;
    end
    endtask

    // Main verification
    initial
    begin

        $dumpfile("simulation/uart_tx.vcd");
        $dumpvars(0, tb_uart_tx);

        clk = 0;
        rst_n = 0;
        baud_tick = 0;
        start = 0;
        data_in = 8'h55;

        // Reset
        repeat(2) @(negedge clk);
        rst_n = 1;

        // Request transmission
        @(negedge clk);
        start = 1;

        @(negedge clk);
        start = 0;

        // Test START bit
        pulse_baud_tick();

        if (tx !== 1'b0) begin
            $display("FAIL: Start bit");
            errors = errors + 1;
        end
        else
            $display("PASS: Start bit");

        // Test 8 data bits (LSB first)
        for (bit_num = 0; bit_num < 8;
             bit_num = bit_num + 1)
        begin

            pulse_baud_tick();

            if (tx !== data_in[bit_num]) begin

                $display("FAIL: Data bit %0d", bit_num);
                errors = errors + 1;

            end
            else begin

                $display("PASS: Data bit %0d = %b",
                         bit_num, tx);

            end

        end

        // Test STOP bit
        pulse_baud_tick();

        if (tx !== 1'b1) begin
            $display("FAIL: Stop bit");
            errors = errors + 1;
        end
        else
            $display("PASS: Stop bit");

        // Test completion
        pulse_baud_tick();

        if (done !== 1'b1 || busy !== 1'b0) begin
            $display("FAIL: Transmission completion");
            errors = errors + 1;
        end
        else
            $display("PASS: Transmission completed");

        // Final result
        if (errors == 0)
            $display("ALL UART TX TESTS PASSED");
        else
            $display("UART TX FAILED: %0d errors", errors);

        #10;
        $finish;

    end

endmodule