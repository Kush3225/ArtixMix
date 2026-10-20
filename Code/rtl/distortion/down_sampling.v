module down_sampling (
    input clk,
    input switch, //Swtich 0 is downsampling, 1 is bit crushing
    input [3:0]in_adc,
    input sample_en, //Sample is ready
    input signed [23:0]in,
    output reg signed [23:0]out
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

    reg [5:0]down_sample_factor;
    reg [5:0]counter = 6'b0;

    always @(*)
        begin
        
           case (in_adc)
                adc_0:                         down_sample_factor  = 6'd0;
                adc_1, adc_1_duplicate:        down_sample_factor  = 6'd1;
                adc_2:                         down_sample_factor  = 6'd2;
                adc_3, adc_3_duplicate:        down_sample_factor  = 6'd3;
                adc_4:                         down_sample_factor  = 6'd5;
                adc_5, adc_5_duplicate:        down_sample_factor  = 6'd7;
                adc_6:                         down_sample_factor  = 6'd11;
                adc_7, adc_7_duplicate:        down_sample_factor  = 6'd15;
                adc_8:                         down_sample_factor  = 6'd23;
                adc_9, adc_9_duplicate:        down_sample_factor  = 6'd31;
                adc_10:                        down_sample_factor  = 6'd47;
                default:                       down_sample_factor  = 6'd0;
            endcase

        end    

    always @(posedge clk)
        begin
            if(sample_en)
                begin
                    if(~switch)
                        begin  
                        
                        if(counter >= down_sample_factor)
                            begin
                                counter <= 6'b0;
                                out <= in;
                            end
                        
                        else
                            begin
                                counter <= counter + 1;
                                out <= 6'b0;
                            end

                        end
                    else 
                        begin
                            out <= in;
                        end
                end
        end


endmodule

