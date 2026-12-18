/*
module vol_control (
    input signed [23:0]in_atten, //input from attenuator after widening
    input [11:0]in_adc_vol_control, //input from ADC_reducer
    output signed [23:0]out_vol
);
*/

module tb_vol_control;

    reg [11:0]in_adc;
    reg [23:0]in_atten;
    wire [23:0]out_vol;

    vol_control uut(.in_adc_vol_control(in_adc), .in_atten(in_atten), .out_vol(out_vol));

    initial 
        begin
            in_adc = 0; 
            in_atten = 0;
        end
    
    always
        begin
          #5 $display("Input from ADC = %d, Input from Laptop = %d, Output = %d", in_adc, in_atten, out_vol);
        end

    initial
        begin
            in_adc = 0; in_atten = 24'h100000; //0000
            #5
            in_adc =  {4'b0001, 8'b0}; in_atten = 24'h100000; 
            #5
            in_adc =  {4'b0010, 8'b0}; in_atten = 24'h100000; 
            #5
            in_adc =  {4'b0011, 8'b0}; in_atten = 24'h100000; 
            #5
            in_adc =  {4'b0100, 8'b0}; in_atten = 24'h100000; 
            #5
            in_adc =  {4'b0101, 8'b0}; in_atten = 24'h100000; 
            #5
            in_adc =  {4'b0110, 8'b0}; in_atten = 24'h100000; 
            #5
            in_adc =  {4'b0111, 8'b0}; in_atten = 24'h100000; 
            #5
            in_adc =  {4'b1000, 8'b0}; in_atten = 24'h100000; 
            #5
            in_adc =  {4'b1001, 8'b0}; in_atten = 24'h100000; 
            #5
            in_adc =  {4'b1010, 8'b0}; in_atten = 24'h100000; 
            #5
            in_adc =  {4'b1011, 8'b0}; in_atten = 24'h100000; 
            #5
            in_adc =  {4'b1100, 8'b0}; in_atten = 24'h100000; 
            #5
            in_adc =  {4'b1101, 8'b0}; in_atten = 24'h100000; 
            #5
            in_adc =  {4'b1110, 8'b0}; in_atten = 24'h100000; 
            #5
            in_adc =  {4'b1111, 8'b0}; in_atten = 24'h100000; 
            #5


            $finish;
        end

        initial
            begin
                $dumpfile("vol_control.vcd");  // Name of output waveform file
                $dumpvars(0, tb_vol_control);      // Dump all signals in testbench
            end


endmodule

