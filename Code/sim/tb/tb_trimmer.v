module tb_trimmer;

    reg [11:0]in_adc;
    reg [15:0]in_sdc;
    wire [23:0]out_vol;

    trimmer_top uut(.in_ADC(in_adc), .in_SDC(in_sdc), .out_vol(out_vol));

    initial 
        begin
            in_adc = 0; 
            in_sdc = 0;
        end
    
    always
        begin
          #5 $display("Input from ADC = %d, Input from SDC = %d, Output = %d", in_adc, {in_sdc, 8'b0}, out_vol);
        end

    initial
        begin
            in_adc = 0; in_sdc = 16'h1000; //0000
            #5
            in_adc =  {4'b0001, 8'b0}; in_sdc = 16'h1000; 
            #5
            in_adc =  {4'b0010, 8'b0}; in_sdc = 16'h1000; 
            #5
            in_adc =  {4'b0011, 8'b0}; in_sdc = 16'h1000; 
            #5
            in_adc =  {4'b0100, 8'b0}; in_sdc = 16'h1000; 
            #5
            in_adc =  {4'b0101, 8'b0}; in_sdc = 16'h1000; 
            #5
            in_adc =  {4'b0110, 8'b0}; in_sdc = 16'h1000; 
            #5
            in_adc =  {4'b0111, 8'b0}; in_sdc = 16'h1000; 
            #5
            in_adc =  {4'b1000, 8'b0}; in_sdc = 16'h1000; 
            #5
            in_adc =  {4'b1001, 8'b0}; in_sdc = 16'h1000; 
            #5
            in_adc =  {4'b1010, 8'b0}; in_sdc = 16'h1000; 
            #5
            in_adc =  {4'b1011, 8'b0}; in_sdc = 16'h1000; 
            #5
            in_adc =  {4'b1100, 8'b0}; in_sdc = 16'h1000; 
            #5
            in_adc =  {4'b1101, 8'b0}; in_sdc = 16'h1000; 
            #5
            in_adc =  {4'b1110, 8'b0}; in_sdc = 16'h1000; 
            #5
            in_adc =  {4'b1111, 8'b0}; in_sdc = 16'h1000; 
            #5
            $finish;
        end


endmodule

