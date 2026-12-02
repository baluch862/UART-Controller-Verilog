//      // verilator_coverage annotation
        module uart_rx #(
            parameter CLK_FREQ  = 50000000,
            parameter BAUD_RATE = 9600
        )(
 510396     input wire clk,
%000001     input wire rst_n,
 000021     input wire rx,
        
%000003     output reg [7:0] data_out,
%000008     output reg data_valid,
%000002     output reg framing_error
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
        
~000016     reg [1:0] state;
 197904     reg [COUNTER_WIDTH-1:0] counter;
~000031     reg [2:0] bit_index;
%000003     reg [7:0] shift_reg;
        
            // Two-stage synchronizer
 000021     reg rx_meta;
 000021     reg rx_sync;
        
 255198     always @(posedge clk or negedge rst_n)
 255198     begin
~255193         if (!rst_n)
%000005         begin
%000005             rx_meta <= 1'b1;
%000005             rx_sync <= 1'b1;
                end
                else
 255193         begin
 255193             rx_meta <= rx;
 255193             rx_sync <= rx_meta;
                end
            end
        
            // UART Receiver FSM
 255198     always @(posedge clk or negedge rst_n)
 255198     begin
~255193         if (!rst_n)
%000005         begin
%000005             state         <= IDLE;
%000005             counter       <= {COUNTER_WIDTH{1'b0}};
%000005             bit_index     <= 3'd0;
%000005             shift_reg     <= 8'd0;
%000005             data_out      <= 8'd0;
%000005             data_valid    <= 1'b0;
%000005             framing_error <= 1'b0;
                end
                else
 255193         begin
 255193             data_valid    <= 1'b0;
 255193             framing_error <= 1'b0;
        
 255193             case (state)
        
                        // IDLE STATE
 057289                 IDLE:
 057289                 begin
 057289                     counter <= {COUNTER_WIDTH{1'b0}};
        
~057285                     if (rx_sync == 1'b0)
%000004                         state <= START;
                        end
        
                        // START BIT VALIDATION
 010416                 START:
 010416                 begin
~010412                     if (counter == HALF_BIT_LAST)
%000004                     begin
%000004                         counter <= {COUNTER_WIDTH{1'b0}};
        
%000004                         if (rx_sync == 1'b0)
%000004                         begin
%000004                             state     <= DATA;
%000004                             bit_index <= 3'd0;
                                end
                                else
%000002                         begin
%000002                             state <= IDLE;
                                end
                            end
                            else
 010412                     begin
 010412                         counter <= counter + 1'b1;
                            end
                        end
        
                        // DATA BIT SAMPLING (LSB FIRST)
 166656                 DATA:
 166656                 begin
~166624                     if (counter == BIT_LAST)
~000032                     begin
~000032                         counter <= {COUNTER_WIDTH{1'b0}};
        
~000032                         shift_reg[bit_index] <= rx_sync;
        
~000028                         if (bit_index == 3'd7)
%000004                         begin
%000004                             state <= STOP;
                                end
                                else
~000028                         begin
~000028                             bit_index <= bit_index + 1'b1;
                                end
                            end
                            else
 166624                     begin
 166624                         counter <= counter + 1'b1;
                            end
                        end
        
                        // STOP BIT VALIDATION
 020832                 STOP:
 020832                 begin
~020828                     if (counter == BIT_LAST)
%000004                     begin
%000004                         counter <= {COUNTER_WIDTH{1'b0}};
%000004                         state   <= IDLE;
        
%000004                         if (rx_sync == 1'b1)
%000004                         begin
%000004                             data_out   <= shift_reg;
%000004                             data_valid <= 1'b1;
                                end
                                else
%000001                         begin
%000001                             framing_error <= 1'b1;
                                end
                            end
                            else
 020828                     begin
 020828                         counter <= counter + 1'b1;
                            end
                        end
        
                        // DEFAULT STATE
%000000                 default:
%000000                 begin
%000000                     state   <= IDLE;
%000000                     counter <= {COUNTER_WIDTH{1'b0}};
                        end
        
                    endcase
                end
            end
        
        endmodule
        
