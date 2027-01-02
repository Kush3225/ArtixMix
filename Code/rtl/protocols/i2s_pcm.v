//Date - 17 - 12 - 26
//Date - 23 - 12 - 26 -> Now Latches input

module i2s_pcm (
    input pclk,  //16.9344 Mhz (384*fs) (pclk = protocol clk)
    input rst,
    input [23:0]in_left,
    input [23:0]in_right,
    output reg lrclk, //44.1Khz (fs)
    output reg bclk, //2.1168 Mhz (48fs)
    output reg out,
    output reg sample_req
);

    localparam bclk_divider = 4'd3;
    reg [3:0]div_bclk; //Divides pclk by 8 to give bclk
    wire tick_bclk = (div_bclk == bclk_divider);
    wire bclk_rise = tick_bclk & ~bclk;
    wire bclk_fall = tick_bclk &  bclk;

    always @(posedge pclk)
        begin
            if (rst) 
                begin
                    bclk <= 0;
                    div_bclk <= 4'b0;
                end
            else if (div_bclk == bclk_divider) 
                begin
                    bclk <= ~bclk;
                    div_bclk <= 4'b0;
                end
            else div_bclk <= div_bclk + 1;
        end

    //Setting up lrclk
    localparam [5:0]lrclk_divider = 6'd23;
    reg [5:0]div_lrclk; //divides bclk by 48

    always @(posedge pclk)
        begin
            if (rst) 
                begin
                    lrclk <= 0;
                    div_lrclk <= 5'b0;
                end
            else if (bclk_fall)
                begin
                    if (div_lrclk == lrclk_divider) 
                        begin
                            lrclk <= ~lrclk;
                            div_lrclk <= 4'b0;
                        end
                    else div_lrclk <= div_lrclk + 1;
                end
        end

    localparam [4:0]no_of_bits = 5'd24;
    reg [4:0]read_pointer;
    
    always @(posedge pclk)
        begin
            
            if (rst)
                begin
                    out <= 1'b0;
                    read_pointer <= 5'b0;
                end
            
            else if (bclk_fall)
                begin
                    out <= in_reg[23 - read_pointer];
                    if (read_pointer == no_of_bits - 1) read_pointer <= 5'b0;
                    else read_pointer <= read_pointer + 1;
                end

        end

    //Sample_req
    //in_reg
    reg [23:0]in_reg;
    always @(posedge pclk)
        
        begin
            sample_req <= 1'b0;
            if(rst) sample_req <= 1'b0;
            else if(div_bclk == 4'b0 && div_lrclk == 5'b00 && bclk) 
                begin
                    sample_req <= 1'b1;
                    if(lrclk) in_reg <= in_right;
                    else in_reg <= in_left;
                end
        end
    
    
endmodule