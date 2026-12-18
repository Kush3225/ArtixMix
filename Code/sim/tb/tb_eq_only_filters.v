`timescale 1ns/1ps
/*
module eq_of (
    input clk,
    input rst,
    input sample_en,
    input signed [23:0]in_vol_control, //From Vol_Control
    output signed [23:0]out_eq // To Distortion
);
*/
module tb_eq_of;

    reg clk;
    reg rst;
    reg sample_en;
    reg signed [23:0] in_vol_control;
    wire signed [23:0] out_eq;

    integer infile;
    integer outfile;
    reg [23:0] sample;

    eq_of dut (
        .clk(clk),
        .rst(rst),
        .sample_en(sample_en),
        .in_vol_control(in_vol_control),
        .out_eq(out_eq)
    );

    // Clock: 100 MHz
    always #5 clk = ~clk;

    initial begin
        clk = 0;
        rst = 1;
        sample_en = 0;
        in_vol_control  = 0;

        infile  = $fopen("input_hpf.txt", "r");
        outfile = $fopen("output_eq.txt", "w");

        if (infile == 0) begin
            $display("ERROR: Could not open input.txt");
            $finish;
        end

        if (outfile == 0) begin
            $display("ERROR: Could not open output.txt");
            $finish;
        end

        repeat (2) @(posedge clk);
        @(negedge clk) rst = 0;

        // Read 24-bit binary samples
        while ($fscanf(infile, "%b\n", sample) == 1) begin
            @(negedge clk);
            in_vol_control = sample;
            sample_en = 1;
            @(posedge clk);
            #1;
            $fwrite(outfile, "%b\n", out_eq);
        end

        $fclose(infile);
        $fclose(outfile);

        $display("Simulation completed.");
        $finish;
    end

endmodule