//-6dB to +6dB gain

module vol_control (
    input signed [23:0]in_atten, //input from attenuator after widening
    input [11:0]in_adc_vol_control, //input from ADC_reducer
    output signed [23:0]out_vol
);
    wire [3:0]control = in_adc_vol_control[11:8];
    reg signed [41:0]temp;
    reg signed [17:0]gain;

    parameter  vol_0 =  4'b0000;
    parameter DB_Neg6_duplicate = 4'b0001;
    parameter DB_Neg6 = 4'b0010;
    parameter DB_Neg5 = 4'b0011;
    parameter DB_Neg4 = 4'b0100;
    parameter DB_Neg3 = 4'b0101;
    parameter DB_Neg2 = 4'b0110;
    parameter DB_Neg1 = 4'b0111;
    parameter DB_0    = 4'b1000;
    parameter DB_Pos1 = 4'b1001;
    parameter DB_Pos2 = 4'b1010;
    parameter DB_Pos3 = 4'b1011;
    parameter DB_Pos4 = 4'b1100;
    parameter DB_Pos5 = 4'b1101;
    parameter DB_Pos6 = 4'b1110;
    parameter DB_Pos6_duplicate = 4'b1111;

    always @(*) begin
        case (control)

            vol_0             : gain = 18'h00000;
            DB_Neg6_duplicate : gain = 18'h0804E;
            DB_Neg6           : gain = 18'h0804E;
            DB_Neg5           : gain = 18'h08FF6;
            DB_Neg4           : gain = 18'h0A186;
            DB_Neg3           : gain = 18'h0B53C;
            DB_Neg2           : gain = 18'h0CB59;
            DB_Neg1           : gain = 18'h0E429;
            DB_0              : gain = 18'h10000;
            DB_Pos1           : gain = 18'h11F3D;
            DB_Pos2           : gain = 18'h14249;
            DB_Pos3           : gain = 18'h1699C;
            DB_Pos4           : gain = 18'h195BC;
            DB_Pos5           : gain = 18'h1C73D;
            DB_Pos6           : gain = 18'h1FECA;
            DB_Pos6_duplicate : gain = 18'h1FECA;

            default: gain = 18'h10000;
        endcase

        temp = in_atten * gain;

    end

    assign out_vol = temp[39:16];

    
endmodule