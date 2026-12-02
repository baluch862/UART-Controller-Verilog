`timescale 1ns/1ps

module tb_uart_edgecases;

    reg clk = 0;
    reg rst_n = 0;

    // RX signals
    reg rx = 1;
    wire [7:0] rx_data;
    wire rx_valid;
    wire framing_error;

    // TX signals
    reg baud_tick = 0;
    reg tx_start = 0;
    reg [7:0] tx_data = 0;
    wire tx;
    wire tx_busy;
    wire tx_done;

    localparam CLKS_PER_BIT = 5208;

    integer errors = 0;
    integer saw_framing_error = 0;
    integer saw_tx_done = 0;

    always #10 clk = ~clk;

    // Capture one-cycle status pulses
    always @(posedge clk) begin
        if (framing_error)
            saw_framing_error <= 1;

        if (tx_done)
            saw_tx_done <= 1;
    end

    uart_rx RX_DUT (
        .clk(clk),
        .rst_n(rst_n),
        .rx(rx),
        .data_out(rx_data),
        .data_valid(rx_valid),
        .framing_error(framing_error)
    );

    uart_tx TX_DUT (
        .clk(clk),
        .rst_n(rst_n),
        .baud_tick(baud_tick),
        .start(tx_start),
        .data_in(tx_data),
        .tx(tx),
        .busy(tx_busy),
        .done(tx_done)
    );

    task pulse_tick;
    begin
        @(negedge clk);
        baud_tick = 1;
        @(negedge clk);
        baud_tick = 0;
    end
    endtask

    task send_rx_frame(input [7:0] value, input stop_bit);
        integer i;
    begin
        @(negedge clk);
        rx = 0;

        repeat(CLKS_PER_BIT) @(negedge clk);

        for (i = 0; i < 8; i = i + 1) begin
            rx = value[i];
            repeat(CLKS_PER_BIT) @(negedge clk);
        end

        rx = stop_bit;
        repeat(CLKS_PER_BIT) @(negedge clk);

        rx = 1;
        repeat(10) @(negedge clk);
    end
    endtask

    initial begin
        // Reset
        repeat(5) @(negedge clk);
        rst_n = 1;

        // RX false start test
        rx = 0;
        repeat(100) @(negedge clk);
        rx = 1;
        repeat(CLKS_PER_BIT) @(negedge clk);

        if (!rx_valid && !framing_error)
            $display("PASS: RX false start rejected");
        else begin
            $display("FAIL: RX false start");
            errors = errors + 1;
        end

        // RX framing error test: stop bit LOW
        send_rx_frame(8'hA5, 0);

        if (saw_framing_error)
            $display("PASS: RX framing error detected");
        else begin
            $display("FAIL: RX framing error not detected");
            errors = errors + 1;
        end

        // TX simultaneous start and baud tick
        @(negedge clk);
        tx_data = 8'hA5;
        tx_start = 1;
        baud_tick = 1;

        @(negedge clk);
        tx_start = 0;
        baud_tick = 0;

        // START state to DATA
        pulse_tick();

        // Remaining DATA bits and STOP
        repeat(8) pulse_tick();
        pulse_tick();

        repeat(3) @(negedge clk);

        if (saw_tx_done)
            $display("PASS: TX simultaneous start and baud tick");
        else begin
            $display("FAIL: TX simultaneous start test");
            errors = errors + 1;
        end

        if (errors == 0)
            $display("ALL EDGE-CASE TESTS PASSED");
        else
            $display("EDGE-CASE TESTS FAILED: %0d", errors);

        $finish;
    end

    initial begin
        #20000000;
        $display("ERROR: Simulation timeout");
        $finish;
    end

endmodule
