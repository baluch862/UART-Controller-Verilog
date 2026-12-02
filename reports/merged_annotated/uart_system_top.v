//      // verilator_coverage annotation
        module uart_system_top #(
            parameter CLK_FREQ  = 50000000,
            parameter BAUD_RATE = 9600
        )(
 510396     input wire clk,
%000001     input wire rst_n,
        
%000008     input wire tx_start,
%000003     input wire [7:0] tx_data,
        
 000021     input wire rx,
        
 000021     output wire tx,
%000008     output wire tx_busy,
%000008     output wire tx_done,
        
%000003     output wire [7:0] rx_data,
%000008     output wire rx_valid,
%000000     output wire rx_framing_error
        );
        
 000098     wire baud_tick;
        
            // Baud Rate Generator
            baud_generator #(
                .CLK_FREQ(CLK_FREQ),
                .BAUD_RATE(BAUD_RATE)
            ) baud_gen (
                .clk(clk),
                .rst_n(rst_n),
                .baud_tick(baud_tick)
            );
        
            // UART Transmitter
            uart_tx transmitter (
                .clk(clk),
                .rst_n(rst_n),
                .baud_tick(baud_tick),
                .start(tx_start),
                .data_in(tx_data),
                .tx(tx),
                .busy(tx_busy),
                .done(tx_done)
            );
        
            // UART Receiver
            uart_rx #(
                .CLK_FREQ(CLK_FREQ),
                .BAUD_RATE(BAUD_RATE)
            ) receiver (
                .clk(clk),
                .rst_n(rst_n),
                .rx(rx),
                .data_out(rx_data),
                .data_valid(rx_valid),
                .framing_error(rx_framing_error)
            );
        
        endmodule
        
