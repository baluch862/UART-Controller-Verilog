`timescale 1ns/1ps

module tb_uart_top;

    reg clk;
    reg rst_n;
    reg tx_start;
    reg [7:0] tx_data;

    wire tx;
    wire busy;
    wire done;

    integer i;
    integer errors = 0;

    localparam CLK_PERIOD = 20;
    localparam CLKS_PER_BIT = 5208;
    localparam BIT_PERIOD = CLK_PERIOD * CLKS_PER_BIT;

    // Device Under Test
    uart_top DUT (
        .clk(clk),
        .rst_n(rst_n),
        .tx_start(tx_start),
        .tx_data(tx_data),
        .tx(tx),
        .busy(busy),
        .done(done)
    );

    // 50 MHz clock
    always #(CLK_PERIOD/2) clk = ~clk;

    initial
    begin
        $dumpfile("simulation/uart_top.vcd");
        $dumpvars(0, tb_uart_top);

        clk = 0;
        rst_n = 0;
        tx_start = 0;
        tx_data = 8'h55;

        // Reset
        #105;
        rst_n = 1;

        // Start transmission request
        @(negedge clk);
        tx_start = 1;

        @(negedge clk);
        tx_start = 0;

        // Wait for start bit
        wait(tx === 1'b0);

        $display("UART transmission started");

        if (busy !== 1'b1) begin
            $display("FAIL: Busy signal");
            errors = errors + 1;
        end

        // Check start bit at its center
        #(BIT_PERIOD/2);

        if (tx !== 1'b0) begin
            $display("FAIL: Start bit");
            errors = errors + 1;
        end
        else
            $display("PASS: Start bit");

        // Check 8 data bits, LSB first
        #(BIT_PERIOD);

        for (i = 0; i < 8; i = i + 1)
        begin
            if (tx !== tx_data[i]) begin
                $display("FAIL: Data bit %0d", i);
                errors = errors + 1;
            end
            else begin
                $display("PASS: Data bit %0d = %b",
                         i, tx);
            end

            #(BIT_PERIOD);
        end

        // Check stop bit
        if (tx !== 1'b1) begin
            $display("FAIL: Stop bit");
            errors = errors + 1;
        end
        else
            $display("PASS: Stop bit");

        // Wait for transmission completion
        wait(done === 1'b1);
        #1;

        if (busy !== 1'b0) begin
            $display("FAIL: Busy did not clear");
            errors = errors + 1;
        end

        if (errors == 0)
            $display("ALL UART INTEGRATION TESTS PASSED");
        else
            $display("UART INTEGRATION FAILED: %0d errors", errors);

        $finish;
    end

    // Simulation timeout
    initial
    begin
        #2000000;
        $display("ERROR: Simulation timeout");
        $finish;
    end

endmodule