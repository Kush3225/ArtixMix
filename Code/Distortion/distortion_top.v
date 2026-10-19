//Starting on 7 - 10 - 26
//Starting again on 16 - 10 - 26

module ADC_reducer (
    input [11:0]in, //input from ADC
    output [3:0]out
);

    assign out = in[11:8];
    
endmodule

module distortion_top (
    input clk,
    input switch,
    input sample_en,
    input [11:0]in_adc_effect,
    input [11:0]in_adc_wet_dry,
    input signed [23:0]in_EQ,
    output signed [23:0]out

);

    wire[3:0]out_adc_effect;
    wire [3:0]out_adc_wet_dry;

    wire[23:0]out_bit_crush;
    wire[23:0]out_down_sample;

    wire [23:0]in_wet;

    ADC_reducer effect(.in(in_adc_effect), .out(out_adc_effect));
    ADC_reducer wetdry(.in(in_adc_wet_dry), .out(out_adc_wet_dry));

    bit_crush bc(.switch(switch), .in_adc(out_adc_effect), .in(in_EQ), .out(out_bit_crush));
    down_sampling ds(.clk(clk), .switch(switch), .sample_en(sample_en), .in_adc(out_adc_effect), .in(in_EQ), .out(out_down_sample));

    assign in_wet = switch ? out_bit_crush : out_down_sample;

    wet_dry WD(.in_adc(out_adc_wet_dry), .in_dry(in_EQ), .in_wet(in_wet), .out(out));
    
endmodule
