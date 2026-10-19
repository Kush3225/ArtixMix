module adc_reducer (
    input [11:0]in, //input from ADC
    output [3:0]out
);

    assign out = in[11:8];
    
endmodule