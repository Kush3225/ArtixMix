//Date - 20-08-2026
//Making it a Trimmer -> -4 db to -60 db

module trimmer_top (
    input [11:0]in_ADC,
    input [15:0]in_SDC,
    output [23:0]out_vol // Given to EQ
);

    wire[3:0]out_adc;
    wire [23:0]out_more_bits;

    bitdepth_increase B1(.in(in_SDC), .out(out_more_bits));
    adc_reducer A1(.in(in_ADC), .out(out_adc));
    vol_control Vol(.in(out_more_bits), .control(out_adc), .out(out_vol));
    
endmodule