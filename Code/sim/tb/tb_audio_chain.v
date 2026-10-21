`timescale 1ns/1ps

// Simple testbench: ADC values are set by hand in the block below.
// Reads  samples.txt      : one 16-bit binary Q1.15 sample per line
// Writes out_samples.txt  : one 24-bit binary Q1.23 sample per line
// Run it from the folder that holds samples.txt (audio_sim.py --simple does this).

module tb_audio_chain;

    // ------------------------------------------------------------------
    // EDIT THESE: knob / ADC settings (12-bit, 0..4095)
    // ------------------------------------------------------------------
    localparam [11:0] ADC_TRIMMER  = 12'hF00;
    localparam [11:0] ADC_LPF_AMP  = 12'hA00;   // EQ: 0 may be the "mute" step, so avoid 0
    localparam [11:0] ADC_BPF_AMP  = 12'h000;   //     pick the value that gives 0 dB in your mapping
    localparam [11:0] ADC_HPF_AMP  = 12'h000;
    localparam        SWITCH       = 1'b1;      // distortion: bit crush / sample loss select
    localparam [11:0] ADC_EFFECT   = 12'h000;
    localparam [11:0] ADC_WET_DRY  = 12'h000;   // all wet, so the effect is easy to hear

    // Clocks between sample_en pulses. Must be >= however many clocks your
    // slowest module needs per sample. 2268 = real 100 MHz / 44.1 kHz timing.
    localparam integer GAP = 10;

    // ------------------------------------------------------------------
    // Signals
    // ------------------------------------------------------------------
    // General
    reg clk;
    reg rst;
    reg sample_en;

    // Trimmer
    reg [11:0] in_adc_trimmer;
    reg signed [15:0] in;

    // EQ
    reg [11:0] in_adc_lpf_amp;
    reg [11:0] in_adc_bpf_amp;
    reg [11:0] in_adc_hpf_amp;

    // Distortion
    reg switch;
    reg [11:0] in_adc_effect;
    reg [11:0] in_adc_wet_dry;

    // Final output
    wire signed [23:0] out;

    integer infile;
    integer outfile;
    integer count;
    reg [15:0] sample;

    audio_chain dut (
        .clk(clk),
        .rst(rst),
        .sample_en(sample_en),
        .in_adc_trimmer(in_adc_trimmer),
        .in(in),
        .in_adc_lpf_amp(in_adc_lpf_amp),
        .in_adc_bpf_amp(in_adc_bpf_amp),
        .in_adc_hpf_amp(in_adc_hpf_amp),
        .switch(switch),
        .in_adc_effect(in_adc_effect),
        .in_adc_wet_dry(in_adc_wet_dry),
        .out(out)
    );

    // Clock: 100 MHz
    always #5 clk = ~clk;

    initial begin
        clk = 0;
        rst = 1;
        sample_en = 0;
        in = 0;
        in_adc_trimmer = ADC_TRIMMER;
        in_adc_lpf_amp = ADC_LPF_AMP;
        in_adc_bpf_amp = ADC_BPF_AMP;
        in_adc_hpf_amp = ADC_HPF_AMP;
        switch         = SWITCH;
        in_adc_effect  = ADC_EFFECT;
        in_adc_wet_dry = ADC_WET_DRY;
        count = 0;

        infile  = $fopen("C:/Users/KUSH/ArtixMix/Code/sim/tb/samples.txt", "r");
        outfile = $fopen("out_samples.txt", "w");

        if (infile == 0) begin
            $display("ERROR: Could not open samples.txt");
            $finish;
        end
        if (outfile == 0) begin
            $display("ERROR: Could not open out_samples.txt");
            $finish;
        end

        repeat (10) @(posedge clk);
        @(negedge clk) rst = 0;
        repeat (4) @(negedge clk);

        // One 16-bit binary sample per line
        while ($fscanf(infile, "%b\n", sample) == 1) begin
            @(negedge clk);
            in = sample;
            sample_en = 1;              // high for exactly one rising edge
            @(negedge clk);
            //sample_en = 0;
            repeat (GAP - 1) @(negedge clk);   // let the chain settle
            $fwrite(outfile, "%b\n", out);
            count = count + 1;
        end

        $fclose(infile);
        $fclose(outfile);

        $display("Simulation completed. %0d samples.", count);
        $finish;
    end

endmodule