module baud_generator #(
    parameter CLK_FREQ  = 50000000,
    parameter BAUD_RATE = 9600
)(
    input  wire clk,
    input  wire rst_n,
    output reg  baud_tick
);

    // Calculate clock cycles per baud tick
    localparam CLKS_PER_BIT = CLK_FREQ / BAUD_RATE;

    // Counter width calculation
    localparam COUNTER_WIDTH = $clog2(CLKS_PER_BIT);

    // Last counter value
   localparam [COUNTER_WIDTH-1:0] LAST_COUNT =
       COUNTER_WIDTH'(CLKS_PER_BIT - 1);

    reg [COUNTER_WIDTH-1:0] counter;

    // Baud rate counter
    always @(posedge clk or negedge rst_n)
    begin
        if (!rst_n)
        begin
            counter   <= {COUNTER_WIDTH{1'b0}};
            baud_tick <= 1'b0;
        end
        else if (counter == LAST_COUNT)
        begin
            counter   <= {COUNTER_WIDTH{1'b0}};
            baud_tick <= 1'b1;
        end
        else
        begin
            counter   <= counter + 1'b1;
            baud_tick <= 1'b0;
        end
    end

endmodule
