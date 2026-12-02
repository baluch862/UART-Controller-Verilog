module uart_rx #(
    parameter CLK_FREQ  = 50000000,
    parameter BAUD_RATE = 9600
)(
    input wire clk,
    input wire rst_n,
    input wire rx,

    output reg [7:0] data_out,
    output reg data_valid,
    output reg framing_error
);

    // Baud rate calculations
    localparam CLKS_PER_BIT = CLK_FREQ / BAUD_RATE;
    localparam HALF_BIT = CLKS_PER_BIT / 2;

    // Counter width
    localparam COUNTER_WIDTH = $clog2(CLKS_PER_BIT);

    // Counter terminal values
    localparam [COUNTER_WIDTH-1:0] HALF_BIT_LAST =
        COUNTER_WIDTH'(HALF_BIT - 1);

    localparam [COUNTER_WIDTH-1:0] BIT_LAST =
        COUNTER_WIDTH'(CLKS_PER_BIT - 1);
    // FSM states
    localparam IDLE  = 2'b00;
    localparam START = 2'b01;
    localparam DATA  = 2'b10;
    localparam STOP  = 2'b11;

    reg [1:0] state;
    reg [COUNTER_WIDTH-1:0] counter;
    reg [2:0] bit_index;
    reg [7:0] shift_reg;

    // Two-stage synchronizer
    reg rx_meta;
    reg rx_sync;

    always @(posedge clk or negedge rst_n)
    begin
        if (!rst_n)
        begin
            rx_meta <= 1'b1;
            rx_sync <= 1'b1;
        end
        else
        begin
            rx_meta <= rx;
            rx_sync <= rx_meta;
        end
    end

    // UART Receiver FSM
    always @(posedge clk or negedge rst_n)
    begin
        if (!rst_n)
        begin
            state         <= IDLE;
            counter       <= {COUNTER_WIDTH{1'b0}};
            bit_index     <= 3'd0;
            shift_reg     <= 8'd0;
            data_out      <= 8'd0;
            data_valid    <= 1'b0;
            framing_error <= 1'b0;
        end
        else
        begin
            data_valid    <= 1'b0;
            framing_error <= 1'b0;

            case (state)

                // IDLE STATE
                IDLE:
                begin
                    counter <= {COUNTER_WIDTH{1'b0}};

                    if (rx_sync == 1'b0)
                        state <= START;
                end

                // START BIT VALIDATION
                START:
                begin
                    if (counter == HALF_BIT_LAST)
                    begin
                        counter <= {COUNTER_WIDTH{1'b0}};

                        if (rx_sync == 1'b0)
                        begin
                            state     <= DATA;
                            bit_index <= 3'd0;
                        end
                        else
                        begin
                            state <= IDLE;
                        end
                    end
                    else
                    begin
                        counter <= counter + 1'b1;
                    end
                end

                // DATA BIT SAMPLING (LSB FIRST)
                DATA:
                begin
                    if (counter == BIT_LAST)
                    begin
                        counter <= {COUNTER_WIDTH{1'b0}};

                        shift_reg[bit_index] <= rx_sync;

                        if (bit_index == 3'd7)
                        begin
                            state <= STOP;
                        end
                        else
                        begin
                            bit_index <= bit_index + 1'b1;
                        end
                    end
                    else
                    begin
                        counter <= counter + 1'b1;
                    end
                end

                // STOP BIT VALIDATION
                STOP:
                begin
                    if (counter == BIT_LAST)
                    begin
                        counter <= {COUNTER_WIDTH{1'b0}};
                        state   <= IDLE;

                        if (rx_sync == 1'b1)
                        begin
                            data_out   <= shift_reg;
                            data_valid <= 1'b1;
                        end
                        else
                        begin
                            framing_error <= 1'b1;
                        end
                    end
                    else
                    begin
                        counter <= counter + 1'b1;
                    end
                end

                // DEFAULT STATE
                default:
                begin
                    state   <= IDLE;
                    counter <= {COUNTER_WIDTH{1'b0}};
                end

            endcase
        end
    end

endmodule
