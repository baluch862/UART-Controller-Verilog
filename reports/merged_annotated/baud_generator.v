//      // verilator_coverage annotation
        module baud_generator #(
            parameter CLK_FREQ  = 50000000,
            parameter BAUD_RATE = 9600
        )(
 510396     input  wire clk,
%000001     input  wire rst_n,
 000098     output reg  baud_tick
        );
        
            // Calculate clock cycles per baud tick
            localparam CLKS_PER_BIT = CLK_FREQ / BAUD_RATE;
        
            // Counter width calculation
            localparam COUNTER_WIDTH = $clog2(CLKS_PER_BIT);
        
            // Last counter value
           localparam [COUNTER_WIDTH-1:0] LAST_COUNT =
               COUNTER_WIDTH'(CLKS_PER_BIT - 1);
        
 255193     reg [COUNTER_WIDTH-1:0] counter;
        
            // Baud rate counter
 255198     always @(posedge clk or negedge rst_n)
 255198     begin
%000005         if (!rst_n)
%000005         begin
%000005             counter   <= {COUNTER_WIDTH{1'b0}};
%000005             baud_tick <= 1'b0;
                end
 255144         else if (counter == LAST_COUNT)
 000049         begin
 000049             counter   <= {COUNTER_WIDTH{1'b0}};
 000049             baud_tick <= 1'b1;
                end
                else
 255144         begin
 255144             counter   <= counter + 1'b1;
 255144             baud_tick <= 1'b0;
                end
            end
        
        endmodule
        
