module uart_system_top #(
    parameter CLK_FREQ  = 50000000,
    parameter BAUD_RATE = 9600
)(
    input wire clk,
    input wire rst_n,

    input wire tx_start,
    input wire [7:0] tx_data,

    input wire rx,

    output wire tx,
    output wire tx_busy,
    output wire tx_done,

    output wire [7:0] rx_data,
    output wire rx_valid,
    output wire rx_framing_error
);

    wire baud_tick;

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
