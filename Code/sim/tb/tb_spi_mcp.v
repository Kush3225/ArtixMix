`timescale 1ns/1ps

module tb_spi_mcp;

    reg clk, rst, in;
    wire sclk, cs_bar;
    wire out_config;
    wire [11:0] fifo_0, fifo_1, fifo_2, fifo_3, fifo_4, fifo_5, fifo_6, fifo_7;
    wire        flag_0, flag_1, flag_2, flag_3, flag_4, flag_5, flag_6, flag_7;

    spi_mcp uut (
        .clk        (clk),
        .rst        (rst),
        .in         (in),
        .sclk       (sclk),
        .cs_bar     (cs_bar),
        .out_config (out_config),
        .fifo_0     (fifo_0),
        .fifo_1     (fifo_1),
        .fifo_2     (fifo_2),
        .fifo_3     (fifo_3),
        .fifo_4     (fifo_4),
        .fifo_5     (fifo_5),
        .fifo_6     (fifo_6),
        .fifo_7     (fifo_7),
        .flag_0     (flag_0),
        .flag_1     (flag_1),
        .flag_2     (flag_2),
        .flag_3     (flag_3),
        .flag_4     (flag_4),
        .flag_5     (flag_5),
        .flag_6     (flag_6),
        .flag_7     (flag_7)
    );

    always #5 clk = ~clk;

    initial 
        begin
            
            clk <= 1'b0;
            rst <= 1'b1;
            in <= 1'b0;

            #10 rst <= 1'b0;
            
            #500 in <= 1'b1;
            #500 in <= 1'b1;
            #500 in <= 1'b1;
            #500 in <= 1'b1;
            #500 in <= 1'b1;
            #500 in <= 1'b1;
            #500 in <= 1'b1;
            #500 in <= 1'b1;
            #500 in <= 1'b1;
            #500 in <= 1'b1;
            #500 in <= 1'b1;
            #500 in <= 1'b1;
            #500 in <= 1'b1;
            #500 in <= 1'b1;
            #500 in <= 1'b1;
            #500 in <= 1'b1;
            #500 in <= 1'b1;
            #500 in <= 1'b1;
            #500 in <= 1'b1;
            #500 in <= 1'b1;
            #500 in <= 1'b1;
            #500 in <= 1'b1;
            #500 in <= 1'b1;
            #500 in <= 1'b1;
            #500 in <= 1'b1;
            #500 in <= 1'b1;
            #500 in <= 1'b1;
            #500 in <= 1'b0;
            #500 in <= 1'b1;
            #500 in <= 1'b0;
            #500 in <= 1'b1;
            #500 in <= 1'b0;
            #500 in <= 1'b1;
            #500 in <= 1'b0;
            #500 in <= 1'b1;
            #500 in <= 1'b0;
            #500 in <= 1'b1;
            #500 in <= 1'b0;
            #500 in <= 1'b1;
            #500 in <= 1'b0;
            #500 in <= 1'b1;
            #500 in <= 1'b0;
            #500 in <= 1'b1;
            #500 in <= 1'b0;
            #500 in <= 1'b1;
            #500 in <= 1'b0;
            #500 in <= 1'b1;
            #500 in <= 1'b0;
            #500 in <= 1'b1;
            #500 in <= 1'b0;
            #500 in <= 1'b1;
            #500 in <= 1'b0;
            #500 in <= 1'b1;
            #500 in <= 1'b0;
            #500 in <= 1'b1;
            #500 in <= 1'b0;
            #500 in <= 1'b1;
            #500 in <= 1'b0;
            #500 in <= 1'b1;
            #500 in <= 1'b0;
            #500 in <= 1'b1;
            #500 in <= 1'b0;
            #500 in <= 1'b1;
            #500 in <= 1'b0;
            #500 in <= 1'b1;
            #500 in <= 1'b0;
            #500 in <= 1'b1;
            #500 in <= 1'b0;
            #500 in <= 1'b1;
            #500 in <= 1'b0;
            #500 in <= 1'b1;
            #500 in <= 1'b0;

            #150000 $finish;

        end

    initial
        begin
            $dumpfile("spi_mcp.vcd");  // Name of output waveform file
            $dumpvars(0, tb_spi_mcp);      // Dump all signals in testbench
        end

endmodule