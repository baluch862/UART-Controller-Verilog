//      // verilator_coverage annotation
        module uart_assertions (
 510396     input logic clk,
%000001     input logic rst_n,
 000021     input logic tx
        );
        
            // TX must remain HIGH during reset
%000000     property tx_idle_during_reset;
%000000         @(posedge clk)
%000000         !rst_n |=> (tx == 1'b1);
            endproperty
        
            assert property (tx_idle_during_reset)
                else $error("FAIL: TX is not HIGH during reset");
        
        endmodule
        
