`timescale 1ns/1ps

module tb_baud_generator;

    reg clk;
    reg rst_n;

    wire baud_tick;

    integer cycle_count = 0;
    integer previous_tick = -1;
    integer tick_interval;
    integer tick_count = 0;

    // DUT instantiation
    baud_generator #(
        .CLK_FREQ(50000000),
        .BAUD_RATE(9600)
    ) DUT (
        .clk(clk),
        .rst_n(rst_n),
        .baud_tick(baud_tick)
    );

    // 50 MHz clock generation
    always #10 clk = ~clk;

    // Count clock cycles and verify baud ticks
    always @(posedge clk)
    begin
        if (!rst_n)
        begin
            cycle_count = 0;
            previous_tick = -1;
        end
        else
        begin
            cycle_count = cycle_count + 1;

            if (baud_tick)
            begin
                tick_count = tick_count + 1;

                if (previous_tick >= 0)
                begin
                    tick_interval = cycle_count - previous_tick;

                    $display("Tick interval = %0d", tick_interval);

                    if (tick_interval == 5208)
                        $display("PASS: Baud timing correct");
                    else
                        $display("FAIL: Incorrect baud timing");
                end

                previous_tick = cycle_count;

                if (tick_count == 3)
                    $finish;
            end
        end
    end

    // Reset and simulation
    initial
    begin
        clk = 0;
        rst_n = 0;

        $dumpfile("simulation/baud_generator.vcd");
        $dumpvars(0, tb_baud_generator);

        #100;
        rst_n = 1;

        #2000000;

        $display("TIMEOUT");
        $finish;
    end

endmodule