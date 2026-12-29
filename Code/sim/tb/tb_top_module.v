`timescale 1ns/1ps
/*
module top_module (
    // General Signals
    input clk,
    input rst,

    //UART Signals
    input in_uart_rx,

    //SPI Signals
    input in_spi_mcp,
    output out_config,
    output sclk,
    output cs_bar,

    //I2S Signals
    input pclk,
    output lrclk,
    output bclk,
    output out,

    //Test Signal
    output signed [23:0]out_test
    
);
*/

// iverilog -o top_module .\rtl\*.v .\rtl\protocols\*.v .\rtl\eq\*.v .\sim\tb\tb_top_module.v
module tb_top_module;

    // General Signals
    reg clk;
    reg rst;

    //UART Signals
    reg in_uart_rx;

    //SPI Signals
    reg in_spi_mcp;
    wire out_config;
    wire sclk;
    wire cs_bar;

    //I2S Signals
    reg pclk;
    wire lrclk;
    wire bclk;
    wire out;

    //Test Signal
    wire signed [23:0]out_test;

    top_module uut(
        .clk(clk),
        .rst(rst),
        .in_uart_rx(in_uart_rx),
        .in_spi_mcp(in_spi_mcp),
        .out_config(out_config),
        .sclk(sclk),
        .cs_bar(cs_bar),
        .pclk(pclk),
        .lrclk(lrclk),
        .bclk(bclk),
        .out(out),
        .out_test(out_test)
    );

    initial
        begin
            $dumpfile("top_module.vcd");  // Name of output waveform file
            $dumpvars(0, tb_top_module);      // Dump all signals in testbench
        end

    always #5 clk = ~clk;  //100 Mhz
    always #29.508 pclk = ~pclk; //16.9344 Mhz

    initial
        begin
            
            clk <= 1'b0;
            rst <= 1'b1;
            in_uart_rx <= 1'b1;
            in_spi_mcp <= 1'b0;
            pclk <= 1'b0;

            #10 rst <= 1'b0;
            #15 in_uart_rx <= 1'b0;
            #515 in_uart_rx <= 1'b1;
            #515 in_uart_rx <= 1'b0;
            #515 in_uart_rx <= 1'b1;
            #515 in_uart_rx <= 1'b0;
            #515 in_uart_rx <= 1'b1;
            #515 in_uart_rx <= 1'b0;
            #515 in_uart_rx <= 1'b1;
            #515 in_uart_rx <= 1'b0;
            #515 in_uart_rx <= 1'b1;
            #515 in_uart_rx <= 1'b0;
            #515 in_uart_rx <= 1'b1;
            #515 in_uart_rx <= 1'b0;
            #515 in_uart_rx <= 1'b1;
            #515 in_uart_rx <= 1'b0;
            #515 in_uart_rx <= 1'b1;
            #515 in_uart_rx <= 1'b0;
            #515 in_uart_rx <= 1'b1;
            #515 in_uart_rx <= 1'b0;
            #515 in_uart_rx <= 1'b1;
            #515 in_uart_rx <= 1'b0;
            #515 in_uart_rx <= 1'b1;
            #515 in_uart_rx <= 1'b0;
            #515 in_uart_rx <= 1'b1;
            #515 in_uart_rx <= 1'b0;
            #515 in_uart_rx <= 1'b1;
            #515 in_uart_rx <= 1'b0;
            #515 in_uart_rx <= 1'b1;
            #515 in_uart_rx <= 1'b0;
            #515 in_uart_rx <= 1'b1;
            #515 in_uart_rx <= 1'b0;
            #515 in_uart_rx <= 1'b1;
            #515 in_uart_rx <= 1'b0;
            #515 in_uart_rx <= 1'b1;
            #515 in_uart_rx <= 1'b0;
            #515 in_uart_rx <= 1'b1;
            #515 in_uart_rx <= 1'b0;
            #515 in_uart_rx <= 1'b1;
            #515 in_uart_rx <= 1'b0;
            #515 in_uart_rx <= 1'b1;
            #515 in_uart_rx <= 1'b0;
            #515 in_uart_rx <= 1'b1;
            #515 in_uart_rx <= 1'b0;
            #515 in_uart_rx <= 1'b1;
            #515 in_uart_rx <= 1'b0;
            #515 in_uart_rx <= 1'b1;
            #515 in_uart_rx <= 1'b0;
            #515 in_uart_rx <= 1'b1;
            #515 in_uart_rx <= 1'b0;
            #515 in_uart_rx <= 1'b1;
            #515 in_uart_rx <= 1'b0;
            #515 in_uart_rx <= 1'b1;
            #515 in_uart_rx <= 1'b0;
            #515 in_uart_rx <= 1'b1;
            #515 in_uart_rx <= 1'b0;
            #515 in_uart_rx <= 1'b1;
            #515 in_uart_rx <= 1'b0;
            #515 in_uart_rx <= 1'b1;
            #515 in_uart_rx <= 1'b0;
            #515 in_uart_rx <= 1'b1;
            #515 in_uart_rx <= 1'b0;
            #515 in_uart_rx <= 1'b1;
            #515 in_uart_rx <= 1'b0;

            #500 $finish;
        end

endmodule