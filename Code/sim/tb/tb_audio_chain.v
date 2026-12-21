`timescale 1ns/1ps
/*
module audio_chain (
    //General Signals
    input clk,
    input rst,
    input sample_en,

    //Atten Signals
    input signed [15:0]in_laptop;

    //Trimmer Signals
    input [11:0]in_adc_vol_control,

    //EQ Signals
    input [11:0]in_adc_lpf_amp,
    input [11:0]in_adc_bpf_amp,
    input [11:0]in_adc_hpf_amp,

    //Final output
    output signed [23:0]out
);
*/

// iverilog -o audio_chain .\rtl\*.v .\rtl\eq\*.v .\sim\tb\tb_audio_chain.v

module tb_audio_chain; 
    reg clk;
    reg rst;
    reg sample_en;
    reg signed [15:0]in_laptop;
    reg signed [11:0]in_adc_vol_control;
    reg signed [11:0]in_adc_lpf_amp;
    reg signed [11:0]in_adc_bpf_amp;
    reg signed [11:0]in_adc_hpf_amp;
    
    wire signed [23:0]out;
    wire signed [23:0]out_shifted = out;

    integer infile;
    integer outfile;
    reg [15:0] sample;

    audio_chain uut(
        .clk(clk),
        .rst(rst),
        .sample_en(sample_en),
        .in_laptop(in_laptop),
        .in_adc_vol_control(in_adc_vol_control),
        .in_adc_lpf_amp(in_adc_lpf_amp),
        .in_adc_bpf_amp(in_adc_bpf_amp),
        .in_adc_hpf_amp(in_adc_hpf_amp),
        .out(out));

    always #5 clk = ~clk;


    initial
        begin
            
            clk <= 1'b0;
            rst <= 1'b1;
            sample_en <= 1'b0;
            in_adc_vol_control <= 12'h8FF;
            in_adc_lpf_amp <= 12'h8FF;
            in_adc_bpf_amp <= 12'h8FF;
            in_adc_hpf_amp <= 12'h8FF;

            infile = $fopen("C:/Users/KUSH/ArtixMix/Code/input_song.txt", "r");
            outfile = $fopen("C:/Users/KUSH/ArtixMix/Code/output_song.txt", "w");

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
                in_laptop = sample;
                sample_en = 1;
                @(posedge clk);
                #1;
                $fwrite(outfile, "%b\n", out_shifted);
            end

            $fclose(infile);
            $fclose(outfile);

            $display("Simulation completed.");
            $finish;

        end

    initial
        begin
            $dumpfile("audio_chain.vcd");  // Name of output waveform file
            $dumpvars(0, tb_audio_chain);      // Dump all signals in testbench
        end

    
endmodule