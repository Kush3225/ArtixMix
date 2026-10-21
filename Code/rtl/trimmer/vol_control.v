module vol_control (
    input signed [23:0]in, //input from SD Card after widening
    input [3:0]control, //input from ADC_reducer
    output signed [23:0]out
);

    reg signed [41:0]temp;
    reg signed [17:0]gain;

    parameter  vol_0 =  4'b0000;
    //parameter db_neg60 = 4'b0001;
    localparam db_neg56 = 4'b0001;
    localparam db_neg52 = 4'b0010;
    localparam db_neg48 = 4'b0011;
    localparam db_neg44 = 4'b0100;
    localparam db_neg40 = 4'b0101;
    localparam db_neg36 = 4'b0110;
    localparam db_neg32 = 4'b0111;
    localparam db_neg28 = 4'b1000;
    localparam db_neg24 = 4'b1001;
    localparam db_neg20 = 4'b1010;
    localparam db_neg16 = 4'b1011;
    localparam db_neg12 = 4'b1100;
    localparam db_neg8  = 4'b1101;
    localparam db_neg4  = 4'b1110;
    localparam db_0     = 4'b1111;



    always @(*) begin
        case (control)

            vol_0    :  gain  = 18'h00000;
            //db_neg60 :  gain  = 18'h00083; 
            db_neg56 :  gain  = 18'h000D0;
            db_neg52 :  gain  = 18'h00149;
            db_neg48 :  gain  = 18'h0020A;
            db_neg44 :  gain  = 18'h0033B;
            db_neg40 :  gain  = 18'h0051F;
            db_neg36 :  gain  = 18'h0081D;
            db_neg32 :  gain  = 18'h00CDC;
            db_neg28 :  gain  = 18'h01462;
            db_neg24 :  gain  = 18'h0204E;
            db_neg20 :  gain  = 18'h03333;
            db_neg16 :  gain  = 18'h05106;
            db_neg12 :  gain  = 18'h080DC;
            db_neg8  :  gain  = 18'h0CBE5;
            db_neg4  :  gain  = 18'h1430D;
            db_0     :  gain  = 18'h1FFFF;

            default: gain = 18'h1FFFF;
        endcase

        temp = in * gain;

    end

    assign out = temp[40:17];
    
endmodule