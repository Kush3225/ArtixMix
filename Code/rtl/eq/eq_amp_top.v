//Date - 20-08-2026

module eq_amp_top (
    input [11:0]in_ADC,
    input signed [23:0]in_filter,
    output signed [23:0]out_adder // Given to Adder
);

    wire [3:0]out_adc;

    adc_reducer A1(.in(in_ADC), .out(out_adc));
    eq_amp AMP(.in(in_filter), .control(out_adc), .out(out_adder));
    
endmodule