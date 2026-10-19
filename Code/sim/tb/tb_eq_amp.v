module tb_eq_amp;

    reg [11:0]in_adc;
    reg [23:0]in_eq;
    wire [23:0]out_eq;

    eq_amp_top uut(.in_ADC(in_adc), .in_filter(in_eq), .out_adder(out_eq));

    initial 
        begin
            in_adc = 0; 
            in_eq = 0;
        end
    
    always
        begin
          #5 $display("Input from ADC = %d, Input from EQ = %d, Output = %d", in_adc, in_eq, out_eq);
        end

    initial
        begin
            in_adc = 0; in_eq = 24'h400000; //0000
            #5
            in_adc =  {4'b0001, 8'b0}; in_eq = 24'h400000; 
            #5
            in_adc =  {4'b0010, 8'b0}; in_eq = 24'h400000; 
            #5
            in_adc =  {4'b0011, 8'b0}; in_eq = 24'h400000; 
            #5
            in_adc =  {4'b0100, 8'b0}; in_eq = 24'h400000; 
            #5
            in_adc =  {4'b0101, 8'b0}; in_eq = 24'h400000; 
            #5
            in_adc =  {4'b0110, 8'b0}; in_eq = 24'h400000; 
            #5
            in_adc =  {4'b0111, 8'b0}; in_eq = 24'h400000; 
            #5
            in_adc =  {4'b1000, 8'b0}; in_eq = 24'h400000; 
            #5
            in_adc =  {4'b1001, 8'b0}; in_eq = 24'h400000; 
            #5
            in_adc =  {4'b1010, 8'b0}; in_eq = 24'h400000; 
            #5
            in_adc =  {4'b1011, 8'b0}; in_eq = 24'h400000; 
            #5
            in_adc =  {4'b1100, 8'b0}; in_eq = 24'h400000; 
            #5
            in_adc =  {4'b1101, 8'b0}; in_eq = 24'h400000; 
            #5
            in_adc =  {4'b1110, 8'b0}; in_eq = 24'h400000; 
            #5
            in_adc =  {4'b1111, 8'b0}; in_eq = 24'h400000; 
            #5
            $finish;
        end

endmodule

