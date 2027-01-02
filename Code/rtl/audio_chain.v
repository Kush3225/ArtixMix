module audio_chain (
    //General Signals
    input clk,
    input rst,
    input sample_en,

    //Atten Signals
    input signed [15:0]in_laptop,

    //Trimmer Signals
    input [11:0]in_adc_vol_control,

    //EQ Signals
    input [11:0]in_adc_lpf_amp,
    input [11:0]in_adc_bpf_amp,
    input [11:0]in_adc_hpf_amp,

    //Final output
    output signed [23:0]out_left,
    output signed [23:0]out_right
);
    
    wire signed [23:0]out_atten, out_vol;

    //Making TDM
    reg flipper;
    always @(posedge clk)
        begin
            if(rst) flipper <= 1'b0;                 // 0 = next sample is left
            else if(sample_en) flipper <= ~flipper;  // toggle once per sample
        end

    atten u_atten(.in_laptop(in_laptop), .out_atten(out_atten));
    vol_control u_vol(.in_atten(out_atten), .in_adc_vol_control(in_adc_vol_control), .out_vol(out_vol));
    eq_top u_eq_left(.clk(clk), .rst(rst), .sample_en(sample_en & ~flipper), .in_vol_control(out_vol), .in_adc_lpf_amp(in_adc_lpf_amp), .in_adc_bpf_amp(in_adc_bpf_amp), .in_adc_hpf_amp(in_adc_hpf_amp), .out_eq(out_left));
    eq_top u_eq_right(.clk(clk), .rst(rst), .sample_en(sample_en & flipper), .in_vol_control(out_vol), .in_adc_lpf_amp(in_adc_lpf_amp), .in_adc_bpf_amp(in_adc_bpf_amp), .in_adc_hpf_amp(in_adc_hpf_amp), .out_eq(out_right));

endmodule