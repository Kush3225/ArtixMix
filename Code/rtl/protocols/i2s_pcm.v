module i2s_pcm (
    input clk,
    input rst,

    input [23:0]data_in,

    output reg lrclk,
    output reg bclk,
    output reg data_out,
    output reg sample_req
);

    //Bclk = 48fs (48 * 44.1Khz)
    //dout = MSB first

    reg [4:0]bclk_counter;  //Counts till 24
    reg [4:0]lrclk_counter;  //Counts till 24?
    reg [23:0]left;
    reg [23:0]right;

    // Making Bclk
    localparam [4:0] bclk_div = 24; //For now, 100Mhz/24 = 48 * 44.1Khz
    
    always @(posedge clk)
        begin
            if (rst) begin
                bclk <= 1'b0;
                bclk_counter <= 0;
            end
            else begin
                if(bclk_counter == bclk_div - 1) begin
                    bclk <= ~bclk;
                    bclk_counter <= 0;
                end
                else bclk_counter <= bclk_counter + 1'b1;
            end
        end

    wire bclk_fall = (bclk_counter == bclk_div - 1) & bclk;


   // Making LRclk
    localparam [4:0] lrclk_div = 24;     // LRCK toggles every 24 BCK cycles
    always @(posedge clk) begin
        if (rst) begin
            lrclk <= 1'b0;
            lrclk_counter <= 0;
        end
        else if (bclk_fall) begin
            if (lrclk_counter == lrclk_div - 1) begin
                lrclk <= ~lrclk;
                lrclk_counter <= 0;
            end
            else lrclk_counter <= lrclk_counter + 1'b1;
        end
    end

    // Data_out
    always @(posedge clk) begin
        if (rst) begin
            data_out   <= 1'b0;
            left       <= 0;
            right      <= 0;
            sample_req <= 1'b0;
        end
        else begin
            sample_req <= 1'b0;
            if (bclk_fall) begin
                // counter 0 = MSB, one BCK after the LRCK edge (I2S delay)
                data_out <= lrclk ? right[23 - lrclk_counter] : left[23 - lrclk_counter];

                if (!lrclk && lrclk_counter == 1)   sample_req <= 1'b1;   // ask chain early in frame
                if ( lrclk && lrclk_counter == 23)  begin                 // last bit of right word
                    left  <= data_in;                                     // new sample for next frame
                    right <= data_in;
                end
            end
        end
    end

endmodule