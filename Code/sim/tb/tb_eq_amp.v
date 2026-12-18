/*
module eq_amp (
    input  signed [23:0]in_filter, //input from EQ after filtering
    input [11:0]in_adc_amp, //input from ADC_reducer
    output signed [23:0]out_filter
);
*/
module tb_eq_amp;

    reg [11:0]in_adc_amp;
    reg [23:0]in_filter;
    wire [23:0]out_filter;

    eq_amp uut(.in_adc_amp(in_adc_amp), .in_filter(in_filter), .out_filter(out_filter));

    initial 
        begin
            in_adc_amp = 0; 
            in_filter = 0;
        end
    
    always
        begin
          #5 $display("Input from ADC = %d, Input from EQ = %d, Output = %d", in_adc_amp, in_filter, out_filter);
        end

    initial
        begin
            in_adc_amp = 0; in_filter = 24'h400000; //0000
            #5
            in_adc_amp =  {4'b0001, 8'b0}; in_filter = 24'h400000; 
            #5
            in_adc_amp =  {4'b0010, 8'b0}; in_filter = 24'h400000; 
            #5
            in_adc_amp =  {4'b0011, 8'b0}; in_filter = 24'h400000; 
            #5
            in_adc_amp =  {4'b0100, 8'b0}; in_filter = 24'h400000; 
            #5
            in_adc_amp =  {4'b0101, 8'b0}; in_filter = 24'h400000; 
            #5
            in_adc_amp =  {4'b0110, 8'b0}; in_filter = 24'h400000; 
            #5
            in_adc_amp =  {4'b0111, 8'b0}; in_filter = 24'h400000; 
            #5
            in_adc_amp =  {4'b1000, 8'b0}; in_filter = 24'h400000; 
            #5
            in_adc_amp =  {4'b1001, 8'b0}; in_filter = 24'h400000; 
            #5
            in_adc_amp =  {4'b1010, 8'b0}; in_filter = 24'h400000; 
            #5
            in_adc_amp =  {4'b1011, 8'b0}; in_filter = 24'h400000; 
            #5
            in_adc_amp =  {4'b1100, 8'b0}; in_filter = 24'h400000; 
            #5
            in_adc_amp =  {4'b1101, 8'b0}; in_filter = 24'h400000; 
            #5
            in_adc_amp =  {4'b1110, 8'b0}; in_filter = 24'h400000; 
            #5
            in_adc_amp =  {4'b1111, 8'b0}; in_filter = 24'h400000; 
            #5
            $finish;
        end



    initial
            begin
                $dumpfile("eq_amp.vcd");  // Name of output waveform file
                $dumpvars(0, tb_eq_amp);      // Dump all signals in testbench
            end

endmodule

