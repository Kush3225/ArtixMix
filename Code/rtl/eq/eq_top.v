module eq_top (
    input clk,
    input rst,
    input sample_en,
    input [11:0]in_adc_lpf_amp,
    input [11:0]in_adc_hpf_amp,
    input [11:0]in_adc_bpf_amp,
    input signed [23:0]in_vol_control, //From Vol_Control
    output signed [23:0]out_eq // To Distortion
);

    wire signed [23:0] out_lpf, out_hpf, out_bpf; //Outputs from filters
    
    wire signed [23:0] out_lpf_amp, out_hpf_amp, out_bpf_amp; //Outputs from Filters after Amps

    reg signed [23:0] out_lpf_amp_delayed, out_hpf_amp_delayed;

    lpf lpf(.clk(clk), .rst(rst), .sample_en(sample_en), .in(in_vol_control), .out(out_lpf));
    bpf bpf(.clk(clk), .rst(rst), .sample_en(sample_en), .in(in_vol_control), .out(out_bpf));
    hpf hpf(.clk(clk), .rst(rst), .sample_en(sample_en), .in(in_vol_control), .out(out_hpf));


    eq_amp lpf_amp(.in_adc_amp(in_adc_lpf_amp), .in_filter(out_lpf), .out_filter(out_lpf_amp));
    eq_amp hpf_amp(.in_adc_amp(in_adc_hpf_amp), .in_filter(out_hpf), .out_filter(out_hpf_amp));
    eq_amp bpf_amp(.in_adc_amp(in_adc_bpf_amp), .in_filter(out_bpf), .out_filter(out_bpf_amp));

        always @(posedge clk) begin
        if (rst) begin
            out_lpf_amp_delayed <= 24'sd0;
            out_hpf_amp_delayed <= 24'sd0;
        end
        else if (sample_en) begin
            out_lpf_amp_delayed <= out_lpf_amp;
            out_hpf_amp_delayed <= out_hpf_amp;
        end
    end

    assign out_eq = out_lpf_amp_delayed + out_bpf_amp + out_hpf_amp_delayed;
    
endmodule



