`timescale 1ns/1ps

module tb_uart;

    reg clk, rst, in;
    wire flag_sample_ready;
    wire [15:0]stack;

    uart_rx uut(.clk(clk), .rst(rst), .in(in), .stack(stack), .flag_sample_ready(flag_sample_ready));

    always #5 clk = ~clk;

    initial 
        begin
        
            clk <= 0;
            rst <= 1;
            in  <= 1;

            #10 rst <= 0;
            #15 in  <= 0;  
            #515 in <= 1;
            #515 in <= 0;
            #515 in <= 1;
            #515 in <= 0;
            #515 in <= 1;
            #515 in <= 0;
            #515 in <= 1;
            #515 in <= 0;
            #515 in <= 1;
            #515 in <= 0;
            #515 in <= 1;
            #515 in <= 0;
            #515 in <= 1;
            #515 in <= 0;
            #515 in <= 1;
            #515 in <= 0;
            #515 in <= 1;
            #515 in <= 0;
            #515 in <= 1;
            #515 in <= 0;
            #515 in <= 1;
            #515 in <= 0;
            #515 in <= 1;
            #515 in <= 0;
            #515 in <= 1;
            #515 in <= 0;
            #515 in <= 1;
            #515 in <= 0;
            #515 in <= 1;
            #515 in <= 0;
            #515 in <= 1;
            #515 in <= 0;
            #515 in <= 1;
            #515 in <= 0;
            #515 in <= 1;
            #515 in <= 1;
            #515 in <= 0;
            #515 in <= 0;
            #515 in <= 0;
            #515 in <= 0;
            #515 in <= 1;
            #515 in <= 0;
            #515 in <= 0;
            #515 in <= 0;
            #515 in <= 1;
            #515 in <= 1;
            #515 in <= 1;
            #515 in <= 1;
           #500 $finish;
        end

    initial
        begin
            $dumpfile("uart_rx.vcd");  // Name of output waveform file
            $dumpvars(0, tb_uart);      // Dump all signals in testbench
        end
    

endmodule