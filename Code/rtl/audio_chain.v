module audio_chain (
    //General Signals
    input clk,
    input rst,
    input sample_en,

    //Trimmer Signals
    input [11:0]in_adc_trimmer,
    input signed [15:0]in,

    //EQ Signals
    input [11:0]in_adc_lpf_amp,
    input [11:0]in_adc_bpf_amp,
    input [11:0]in_adc_hpf_amp,

    //Distortion Signals
    input switch,
    input [11:0]in_adc_effect,
    input [11:0]in_adc_wet_dry,

    //Final output
    output signed [23:0]out
);
    
    wire signed [23:0]out_trimmer, out_eq;

    trimmer_top u_trim(.in_sdc(in), .in_adc_trimmer(in_adc_trimmer), .out_trimmer(out_trimmer));
    eq_top u_eq(.clk(clk), .rst(rst), .sample_en(sample_en), .in_adc_lpf_amp(in_adc_lpf_amp), .in_adc_bpf_amp(in_adc_bpf_amp), .in_adc_hpf_amp(in_adc_hpf_amp), .in_trimmer(out_trimmer), .out_eq(out_eq));
    distortion_top u_dist(.clk(clk), .switch(switch), .sample_en(sample_en), .in_adc_effect(in_adc_effect), .in_adc_wet_dry(in_adc_wet_dry), .in_eq(out_eq), .out_distortion(out));


endmodule