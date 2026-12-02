//      // verilator_coverage annotation
        module uart_tx (
 510396     input wire clk,
%000001     input wire rst_n,
        
 000098     input wire baud_tick,
%000008     input wire start,
%000003     input wire [7:0] data_in,
        
~000021     output reg tx,
%000008     output reg busy,
%000008     output reg done
        );
        
            // FSM states
            localparam IDLE  = 2'b00;
            localparam START = 2'b01;
            localparam DATA  = 2'b10;
            localparam STOP  = 2'b11;
        
~000016     reg [1:0] state;
        
            // Data storage
~000015     reg [7:0] shift_reg;
        
            // Data bit counter
~000031     reg [2:0] bit_index;
        
            // Stores a start request until the next baud tick
%000008     reg start_pending;
        
 255198     always @(posedge clk or negedge rst_n)
 255198     begin
~255193         if (!rst_n)
%000005         begin
%000005             state         <= IDLE;
%000005             shift_reg     <= 8'b0;
%000005             bit_index     <= 3'b0;
%000005             tx            <= 1'b1;
%000005             busy          <= 1'b0;
%000005             done          <= 1'b0;
%000005             start_pending <= 1'b0;
                end
        
                else
 255193         begin
 255193             done <= 1'b0;
        
 255193             case (state)
        
 057404                 IDLE:
 057404                 begin
 057404                     tx <= 1'b1;
        
~057403                     if (start && !start_pending)
%000004                     begin
%000004                         shift_reg     <= data_in;
%000004                         start_pending <= 1'b1;
%000004                         busy          <= 1'b1;
                            end
        
~057403                     if (baud_tick && (start_pending || start))
%000004                     begin
%000004                         if (start && !start_pending)
%000001                             shift_reg <= data_in;
        
%000004                         tx            <= 1'b0;
%000004                         state         <= START;
%000004                         start_pending <= 1'b0;
%000004                         bit_index     <= 3'b0;
%000004                         busy          <= 1'b1;
                            end
                        end
        
~020832                 START:
~020832                 begin
~020828                     if (baud_tick)
%000004                     begin
%000004                         tx        <= shift_reg[0];
%000004                         state     <= DATA;
%000004                         bit_index <= 3'b0;
                            end
                        end
        
 166656                 DATA:
 166656                 begin
~166624                     if (baud_tick)
~000032                     begin
~000028                         if (bit_index == 3'd7)
%000004                         begin
%000004                             tx    <= 1'b1;
%000004                             state <= STOP;
                                end
                                else
~000028                         begin
~000028                             shift_reg <= {1'b0, shift_reg[7:1]};
~000028                             tx        <= shift_reg[1];
~000028                             bit_index <= bit_index + 1'b1;
                                end
                            end
                        end
        
~020832                 STOP:
~020832                 begin
~020828                     if (baud_tick)
%000004                     begin
%000004                         tx    <= 1'b1;
%000004                         state <= IDLE;
%000004                         busy  <= 1'b0;
%000004                         done  <= 1'b1;
                            end
                        end
        
%000000                 default:
%000000                 begin
%000000                     state         <= IDLE;
%000000                     tx            <= 1'b1;
%000000                     busy          <= 1'b0;
%000000                     start_pending <= 1'b0;
                        end
        
                    endcase
                end
            end
        
        endmodule
        
