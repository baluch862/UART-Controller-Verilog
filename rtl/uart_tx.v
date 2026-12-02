module uart_tx (
    input wire clk,
    input wire rst_n,

    input wire baud_tick,
    input wire start,
    input wire [7:0] data_in,

    output reg tx,
    output reg busy,
    output reg done
);

    // FSM states
    localparam IDLE  = 2'b00;
    localparam START = 2'b01;
    localparam DATA  = 2'b10;
    localparam STOP  = 2'b11;

    reg [1:0] state;

    // Data storage
    reg [7:0] shift_reg;

    // Data bit counter
    reg [2:0] bit_index;

    // Stores a start request until the next baud tick
    reg start_pending;

    always @(posedge clk or negedge rst_n)
    begin
        if (!rst_n)
        begin
            state         <= IDLE;
            shift_reg     <= 8'b0;
            bit_index     <= 3'b0;
            tx            <= 1'b1;
            busy          <= 1'b0;
            done          <= 1'b0;
            start_pending <= 1'b0;
        end

        else
        begin
            done <= 1'b0;

            case (state)

                IDLE:
                begin
                    tx <= 1'b1;

                    if (start && !start_pending)
                    begin
                        shift_reg     <= data_in;
                        start_pending <= 1'b1;
                        busy          <= 1'b1;
                    end

                    if (baud_tick && (start_pending || start))
                    begin
                        if (start && !start_pending)
                            shift_reg <= data_in;

                        tx            <= 1'b0;
                        state         <= START;
                        start_pending <= 1'b0;
                        bit_index     <= 3'b0;
                        busy          <= 1'b1;
                    end
                end

                START:
                begin
                    if (baud_tick)
                    begin
                        tx        <= shift_reg[0];
                        state     <= DATA;
                        bit_index <= 3'b0;
                    end
                end

                DATA:
                begin
                    if (baud_tick)
                    begin
                        if (bit_index == 3'd7)
                        begin
                            tx    <= 1'b1;
                            state <= STOP;
                        end
                        else
                        begin
                            shift_reg <= {1'b0, shift_reg[7:1]};
                            tx        <= shift_reg[1];
                            bit_index <= bit_index + 1'b1;
                        end
                    end
                end

                STOP:
                begin
                    if (baud_tick)
                    begin
                        tx    <= 1'b1;
                        state <= IDLE;
                        busy  <= 1'b0;
                        done  <= 1'b1;
                    end
                end

                default:
                begin
                    state         <= IDLE;
                    tx            <= 1'b1;
                    busy          <= 1'b0;
                    start_pending <= 1'b0;
                end

            endcase
        end
    end

endmodule
