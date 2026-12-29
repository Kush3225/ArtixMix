//Date - 15 - 12 - 26
//sender must leave at least one idle bit between bytes

module uart_rx (
    input clk,
    input rst,
    input in,
    output reg flag_sample_ready,
    output reg signed [15:0]stack
);
    
    parameter S0 = 1'b0;
    parameter S1 = 1'b1;

    localparam frame_length = 4'b1001;  //10 bit frame length, start bit, 8 data bits, stop bit
    localparam baud_count = 6'b110001; // Number of clock cyles (here we have 50 clock cycles)
    localparam sample_point = (baud_count + 1) >> 1; //Mid point of the number of clock cycles so we divide the baud_number by 2 by right shift

    //Making two counters -> 1st is 0 to 49 which is for each bit
    //                       2nd is 0 to 9 for the entire frame
    //When the 1st one resets, 2nd one updates
    reg [3:0]write_pointer;
    reg [5:0]counter_bit;
    reg [3:0]counter_frame;

    reg in_0, in_1; // To avoid metastability

    always @(posedge clk)
        begin
            if (rst)
            begin
                in_0 <= 1'b1;
                in_1 <= 1'b1;
            end
            else 
            begin
                in_0 <= in;
                in_1 <= in_0;
            end
        end

    reg state, next_state;
 
    always @(*)
        begin
            case (state)
                S0 : begin
                    if(in_1) next_state = S0;
                    else next_state = S1;
                end
                S1 : begin
                    if(counter_frame == 4'd0 && counter_bit == sample_point && in_1) next_state = S0;  // false start
                    else if(counter_frame == frame_length && counter_bit == baud_count) next_state = S0;
                    else next_state = S1;
                end
                default: next_state = S0;
            endcase
        end


    always @(posedge clk)
        begin
            if (rst) state <= S0;
            else state  <= next_state;
        end


    always @(posedge clk)
        begin
            if(rst || state == S0)
                begin
                    counter_bit <= 6'b0;
                    counter_frame <= 4'b0;
                end
            else 
                begin
                    if(counter_bit == baud_count)
                        begin
                            counter_bit <= 6'b0;
                            counter_frame <= counter_frame + 1;
                        end 
                    else counter_bit <= counter_bit + 1'b1;
                    if(counter_frame == frame_length && counter_bit == baud_count) counter_frame <= 4'b0;
                end
        end


    always @(posedge clk)
        begin
            flag_sample_ready <= 1'b0;
            if (rst)
                begin
                    stack <= 16'b0;
                    write_pointer <= 4'b0;
                end
            else if(counter_bit == sample_point && counter_frame > 1'b0 && counter_frame < frame_length) 
                begin
                    stack[write_pointer] <= in_1;
                    write_pointer <= write_pointer + 1;
                    if (write_pointer == 4'b1111) flag_sample_ready <= 1'b1;
                end
        end
    



endmodule

