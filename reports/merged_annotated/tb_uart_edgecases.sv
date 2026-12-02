//      // verilator_coverage annotation
        `timescale 1ns/1ps
        
        module tb_uart_edgecases;
        
~114858     reg clk = 0;
%000001     reg rst_n = 0;
        
            // RX signals
~000013     reg rx = 1;
%000000     wire [7:0] rx_data;
%000000     wire rx_valid;
%000002     wire framing_error;
        
            // TX signals
~000022     reg baud_tick = 0;
%000002     reg tx_start = 0;
%000001     reg [7:0] tx_data = 0;
%000009     wire tx;
%000002     wire tx_busy;
%000002     wire tx_done;
        
            localparam CLKS_PER_BIT = 5208;
        
%000001     integer errors = 0;
%000001     integer saw_framing_error = 0;
%000001     integer saw_tx_done = 0;
        
 114858     always #10 clk = ~clk;
        
            // Capture one-cycle status pulses
 057429     always @(posedge clk) begin
~057428         if (framing_error)
%000001             saw_framing_error <= 1;
        
~057428         if (tx_done)
%000001             saw_tx_done <= 1;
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
        
 000010     task pulse_tick;
 000010     begin
 000010         @(negedge clk);
 000010         baud_tick = 1;
 000010         @(negedge clk);
 000010         baud_tick = 0;
            end
            endtask
        
%000001     task send_rx_frame(input [7:0] value, input stop_bit);
                integer i;
%000001     begin
%000001         @(negedge clk);
%000001         rx = 0;
        
~005208         repeat(CLKS_PER_BIT) @(negedge clk);
        
%000008         for (i = 0; i < 8; i = i + 1) begin
%000008             rx = value[i];
~041664             repeat(CLKS_PER_BIT) @(negedge clk);
                end
        
%000001         rx = stop_bit;
~005208         repeat(CLKS_PER_BIT) @(negedge clk);
        
%000001         rx = 1;
~000010         repeat(10) @(negedge clk);
            end
            endtask
        
%000001     initial begin
                // Reset
%000005         repeat(5) @(negedge clk);
%000001         rst_n = 1;
        
                // RX false start test
%000001         rx = 0;
~000100         repeat(100) @(negedge clk);
%000001         rx = 1;
~005208         repeat(CLKS_PER_BIT) @(negedge clk);
        
%000001         if (!rx_valid && !framing_error)
%000001             $display("PASS: RX false start rejected");
%000000         else begin
%000000             $display("FAIL: RX false start");
%000000             errors = errors + 1;
                end
        
                // RX framing error test: stop bit LOW
%000001         send_rx_frame(8'hA5, 0);
        
%000001         if (saw_framing_error)
%000001             $display("PASS: RX framing error detected");
%000000         else begin
%000000             $display("FAIL: RX framing error not detected");
%000000             errors = errors + 1;
                end
        
                // TX simultaneous start and baud tick
%000001         @(negedge clk);
%000001         tx_data = 8'hA5;
%000001         tx_start = 1;
%000001         baud_tick = 1;
        
%000001         @(negedge clk);
%000001         tx_start = 0;
%000001         baud_tick = 0;
        
                // START state to DATA
%000001         pulse_tick();
        
                // Remaining DATA bits and STOP
%000008         repeat(8) pulse_tick();
%000001         pulse_tick();
        
%000003         repeat(3) @(negedge clk);
        
%000001         if (saw_tx_done)
%000001             $display("PASS: TX simultaneous start and baud tick");
%000000         else begin
%000000             $display("FAIL: TX simultaneous start test");
%000000             errors = errors + 1;
                end
        
%000001         if (errors == 0)
%000001             $display("ALL EDGE-CASE TESTS PASSED");
                else
%000000             $display("EDGE-CASE TESTS FAILED: %0d", errors);
        
%000001         $finish;
            end
        
%000000     initial begin
%000000         #20000000;
%000000         $display("ERROR: Simulation timeout");
%000000         $finish;
            end
        
        endmodule
        
