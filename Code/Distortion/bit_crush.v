module bit_crush (
    input                    switch,   //Swtich 0 is downsampling, 1 is bit crushing
    input  [3:0]             in_adc,   // from adc_reducer
    input  signed [23:0]     in,       // from EQ
    output reg signed [23:0] out
);

    parameter adc_0           = 4'b0000;
    parameter adc_1           = 4'b0001;
    parameter adc_1_duplicate = 4'b0010;
    parameter adc_2           = 4'b0011;
    parameter adc_3           = 4'b0100;
    parameter adc_3_duplicate = 4'b0101;
    parameter adc_4           = 4'b0110;
    parameter adc_5           = 4'b0111;
    parameter adc_5_duplicate = 4'b1000;
    parameter adc_6           = 4'b1001;
    parameter adc_7           = 4'b1010;
    parameter adc_7_duplicate = 4'b1011;
    parameter adc_8           = 4'b1100;
    parameter adc_9           = 4'b1101;
    parameter adc_9_duplicate = 4'b1110;
    parameter adc_10          = 4'b1111;

    reg [23:0] mask;

    always @(*) begin
        mask = 24'hFFFFFF;               // default: no crushing

        case (in_adc)
            adc_0:                          mask = 24'hFFFFFF;
            adc_1, adc_1_duplicate:         mask = 24'hFFF000;
            adc_2:                          mask = 24'hFFE000;
            adc_3, adc_3_duplicate:         mask = 24'hFFC000;
            adc_4:                          mask = 24'hFF8000;
            adc_5, adc_5_duplicate:         mask = 24'hFF0000;
            adc_6:                          mask = 24'hFE0000;
            adc_7, adc_7_duplicate:         mask = 24'hFC0000;
            adc_8:                          mask = 24'hF80000;
            adc_9, adc_9_duplicate:         mask = 24'hF00000;
            adc_10:                         mask = 24'hE00000;
            default:                        mask = 24'hFFFFFF;
        endcase

        if (switch)
            out = in & mask;             // bit crush
        else
            out = in;                    // bypass
    end

endmodule