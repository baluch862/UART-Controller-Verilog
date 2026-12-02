module uart_top (
    input wire clk,
    input wire rst_n,

    input wire tx_start,
    input wire [7:0] tx_data,

    output wire tx,
    output wire busy,
    output wire done
);

    wire baud_tick;

    // Baud Rate Generator
    baud_generator #(
        .CLK_FREQ(50000000),
        .BAUD_RATE(9600)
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
        .busy(busy),
        .done(done)
    );

endmodule
