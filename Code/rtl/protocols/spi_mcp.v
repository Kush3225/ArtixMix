//Date - 16 - 12 - 26
//Date - 23 - 12 - 26 (Making so that everything is in clk domain)
//There is an offset of one, which can be fixed in future work

module spi_mcp (
    input clk,
    input rst,
    output reg cs_bar //Chip select bar
    output reg sclk, //SPI clock 2Mhz for VDD = 5V and 1Mhz for Vdd = 2.7V
    output reg sclk, //SPI clock 2Mhz for VDD = 5V and 1Mhz for Vdd = 2.7V
    input in,  //from dout pin
    output reg [7:0]flag,
    output reg [11:0]fifo_0, //Input from Channel 0
    output reg [11:0]fifo_1, //Input from Channel 1
    output reg [11:0]fifo_2, //Input from Channel 2
    output reg [11:0]fifo_3, //Input from Channel 3
    output reg [11:0]fifo_4, //Input from Channel 4
    output reg [11:0]fifo_5, //Input from Channel 5
    output reg [11:0]fifo_6, //Input from Channel 6
    output reg [11:0]fifo_7, //Input from Channel 7
);

    //Handling Metastability
    reg in_0, in_1;

    always @(posedge clk)
        begin
            in_0 <= in;
            in_1 <= in_0;
        end

    //Making FSM
    parameter [1:0]S0 = 2'b00; //Idle, CS_Bar = 1
    parameter [1:0]S1 = 2'b01; //CS_Bar = 0, start sclk, giving config (count of 4)
    parameter [1:0]S2 = 2'b10; //Empty Clock Cycle
    parameter [1:0]S3 = 2'b11; //sampling "in" (count of 13 [1 NULL plus 12 bits])

   reg [1:0]state, next_state;

    always @(*)
        begin
            if (rst)
                begin
                    cs_bar = 1'b1;
                    next_state = S0;
                    //set_config = 3'b000;
                    //flag = 7'b0;
                end
            else 
                begin
                    case (state)
                        S0 : begin
                            //flag <= 7'b0;
                            cs_bar = 1'b1;
                            next_state = S1;
                        end
                        S1 : begin
                            cs_bar = 1'b0;
                            next_state = (counter_config == 3'b100) ? S2 : S1;
                        end
                        S2 : begin
                            cs_bar = 1'b0;
                            //set_config = set_config + 1;
                            next_state = S3; 
                        end
                        S3 : begin
                            cs_bar = 1'b0;
                            next_state = (counter_data == 4'b1100) ? S0 : S3;
                            //flag[set_config] = 1'b1;
                        end
                        default: 
                            begin
                                cs_bar = 1'b1;
                                next_state = S0;
                                //set_config = 3'b000;
                                //flag[set_config] = 1'b0;
                            end
                    endcase
                end

        end
    
    always @(posedge clk)
        begin
            if(rst) 
                begin
                    state <= 2'b00;
                end
            else if (sclk_fall) state <= next_state;
        end
    
    
    //Setting up SCLK

    reg [5:0]counter_clk;
    reg [2:0]counter_config;
    reg [4:0]counter_data;

    localparam sclk_divider = 6'd49;
    reg [5:0]div_sclk; //Divides clk by 49 to give sclk
    wire tick_sclk = (counter_clk == sclk_divider);
    wire sclk_rise = tick_sclk & ~sclk;
    wire sclk_fall = tick_sclk &  sclk;

    always @(posedge clk)
        begin
            
            if(rst) 
                begin
                    counter_clk <= 6'b0;
                    sclk <= 1'b0;
                end
            else if(counter_clk == sclk_divider)
                begin
                    counter_clk <= 6'b0;
                    sclk <= ~sclk;
                end
            else counter_clk <= counter_clk + 1;

        end

    always @(posedge clk)
        begin
            if(rst || state == S0) 
            begin
                counter_config <= 0;
                counter_data <= 0;
            end
        else if(sclk_fall)
        begin
            counter_config <= counter_config + 1;

            if(state == S2)
                counter_data <= 0;
            else
                counter_data <= counter_data + 1;
        end

        end 
    
    //Setting up outputs for Din pin and input from Dout pin 
    reg [2:0] set_config;

    always @(posedge clk)
        begin
            if(rst)
                begin
                    set_config <= 3'b0;
                    flag <= 8'b0;
                end
            else if(sclk_fall) 
                begin
                    if(state == S0)
                        begin
                            flag <= 8'b0;
                        end
                    else if(state == S2)
                        begin
                            set_config <= set_config + 1;
                        end
                    else if(next_state == S0)
                        begin
                            flag[set_config - 3'd1] <= 1'b1;
                        end
                end
        end

    always @(posedge clk)
        begin
            if (rst) begin
                fifo_0 <= 12'b0; fifo_1 <= 12'b0; fifo_2 <= 12'b0; fifo_3 <= 12'b0;
                fifo_4 <= 12'b0; fifo_5 <= 12'b0; fifo_6 <= 12'b0; fifo_7 <= 12'b0;
            end
            else if(sclk_rise) begin
                // conversion for channel set_config is starting: its data is about to change
                if (state == S3) begin
                    if (counter_data > 0) begin
                        case (set_config)
                            3'b001 : fifo_0[12 - counter_data] <= in_1;
                            3'b010 : fifo_1[12 - counter_data] <= in_1;
                            3'b011 : fifo_2[12 - counter_data] <= in_1;
                            3'b100 : fifo_3[12 - counter_data] <= in_1;
                            3'b101 : fifo_4[12 - counter_data] <= in_1;
                            3'b110 : fifo_5[12 - counter_data] <= in_1;
                            3'b111 : fifo_6[12 - counter_data] <= in_1;
                            3'b000 : fifo_7[12 - counter_data] <= in_1;
                        endcase
                    end
                end
            end
        end

    always @(posedge clk)
        begin
            if (rst) out_config <= 1'b0;
            else if(sclk_fall)
            begin 
                case (state)
                    S0: out_config <= 1'b1;                  // start bit, ready before the 1st rising edge
                    S1: case (counter_config)
                            3'd0: out_config <= 1'b1;        // SGL/DIFF
                            3'd1: out_config <= set_config[2]; // D2
                            3'd2: out_config <= set_config[1]; // D1
                            3'd3: out_config <= set_config[0]; // D0
                            default: out_config <= 1'b0;
                        endcase
                    default: out_config <= 1'b0;
                endcase
            end
        end

    
endmodule