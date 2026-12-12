//Date - 12-12-2026
//This Reduces all inputs by 12 db ( -12 db gain ) so we have more headroom to work with

module atten (
    input signed [15:0]in_sdc, //Input from SD Card
    output signed [23:0]out_atten // Output given to Trimmer
);

    wire signed [23:0]out_more_bits;

    bitdepth_increase B1(.in(in_sdc), .out(out_more_bits));

    assign out_atten = out_more_bits >>> 2;
    
endmodule