`timescale  1ns/1ps

module tb_i2s_pcm ;
    
    reg clk;
    reg rst;
    reg [23:0]in;
    wire lrclk;
    wire bclk;
    wire out;
    wire sample_req;

    i2s_pcm uut(.clk(clk), .rst(rst), .in(in), .lrclk(lrclk), .bclk(bclk), .out(out), .sample_req(sample_req));

    // 16.9344 MHz: half period = 29.5257 ns (rounds to 29.526 ns at 1 ps resolution)
    localparam real HALF_PERIOD = 29.5257;
    
    always #(HALF_PERIOD) clk = ~clk;

    initial
        begin
            clk <= 1'b0;
            rst <= 1'b1;
            in <= 24'hA73C5E;
            #50 rst <= 1'b0;
            #11650 in <= 24'h712AB0;
            #500000 $finish;
        end

    initial
        begin
            $dumpfile("i2s_pcm.vcd");  // Name of output waveform file
            $dumpvars(0, tb_i2s_pcm);      // Dump all signals in testbench
        end

endmodule