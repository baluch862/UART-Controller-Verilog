module uart_assertions (
    input logic clk,
    input logic rst_n,
    input logic tx
);

    // TX must remain HIGH during reset
    property tx_idle_during_reset;
        @(posedge clk)
        !rst_n |=> (tx == 1'b1);
    endproperty

    assert property (tx_idle_during_reset)
        else $error("FAIL: TX is not HIGH during reset");

endmodule
