//Date - 12-12-2026
//This Reduces all inputs by 12 db ( -12 db gain ) so we have more headroom to work with

module atten (
    input signed [15:0]in_laptop, //Input from Laptop using UART
    output signed [23:0]out_atten // Output given to Vol_Control
);

    localparam signed [17:0]db_neg12 = 18'h0809C;
    wire signed[23:0]padded = {in_laptop, 8'b0};
    wire signed[41:0]temp = padded * db_neg12;
    assign out_atten = temp[40:17];

    
endmodule