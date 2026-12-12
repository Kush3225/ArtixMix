//Date - 20-08-2026
//Making it a Trimmer -> -6 db to -18 db

module trimmer_top (
    input [11:0]in_adc_vol_control,
    input signed [23:0]in_atten,
    output signed [23:0]out_vol_control // Given to EQ
);

    wire[3:0]out_adc;

    adc_reducer A1(.in(in_adc_vol_control), .out(out_adc));
    vol_control Vol(.in(in_atten), .control(out_adc), .out(out_vol_control));
    
endmodule