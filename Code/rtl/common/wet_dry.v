//Date - 19 - 10 - 26

module wet_dry (
    input [3:0]in_adc,
    input signed [23:0]in_dry,
    input signed [23:0]in_wet,
    output signed [23:0]out
);

    parameter adc_0  = 4'b0000;
    parameter adc_1  = 4'b0001;
    parameter adc_2  = 4'b0010;
    parameter adc_3  = 4'b0011;
    parameter adc_4  = 4'b0100;
    parameter adc_5  = 4'b0101;
    parameter adc_6  = 4'b0110;
    parameter adc_7  = 4'b0111;
    parameter adc_8  = 4'b1000;
    parameter adc_9  = 4'b1001;
    parameter adc_10 = 4'b1010;
    parameter adc_11 = 4'b1011;
    parameter adc_12 = 4'b1100;
    parameter adc_13 = 4'b1101;
    parameter adc_14 = 4'b1110;
    parameter adc_15 = 4'b1111;

    parameter signed coeff_0 = 18'h00000; //0.0000
    parameter signed coeff_1 = 18'h02000; //0.0625
    parameter signed coeff_2 = 18'h04000; //0.125
    parameter signed coeff_3 = 18'h06000; //0.1875
    parameter signed coeff_4 = 18'h08000; //0.25
    parameter signed coeff_5 = 18'h0A000; //0.3125
    parameter signed coeff_6 = 18'h0C000; //0.375
    parameter signed coeff_7 = 18'h0E000; //0.4375
    parameter signed coeff_8 = 18'h10000; //0.5

    reg [41:0]temp;

    always @(*)
        begin
        
            case (in_adc)
                adc_0  : temp = in_dry * coeff_8 + in_wet * coeff_0;
                adc_1  : temp = in_dry * coeff_8 + in_wet * coeff_1;
                adc_2  : temp = in_dry * coeff_8 + in_wet * coeff_2;
                adc_3  : temp = in_dry * coeff_8 + in_wet * coeff_3;
                adc_4  : temp = in_dry * coeff_8 + in_wet * coeff_4;
                adc_5  : temp = in_dry * coeff_8 + in_wet * coeff_5;
                adc_6  : temp = in_dry * coeff_8 + in_wet * coeff_6;
                adc_7  : temp = in_dry * coeff_8 + in_wet * coeff_7;
                adc_8  : temp = in_dry * coeff_7 + in_wet * coeff_8;
                adc_9  : temp = in_dry * coeff_6 + in_wet * coeff_8;
                adc_10 : temp = in_dry * coeff_5 + in_wet * coeff_8;
                adc_11 : temp = in_dry * coeff_4 + in_wet * coeff_8;
                adc_12 : temp = in_dry * coeff_3 + in_wet * coeff_8;
                adc_13 : temp = in_dry * coeff_2 + in_wet * coeff_8;
                adc_14 : temp = in_dry * coeff_1 + in_wet * coeff_8;
                adc_15 : temp = in_dry * coeff_0 + in_wet * coeff_8;

                default : temp = in_dry * coeff_8 + in_wet * coeff_0; 
            endcase

        end

        assign out = temp[40:17];
    
endmodule