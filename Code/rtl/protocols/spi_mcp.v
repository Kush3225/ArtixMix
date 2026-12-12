
module spi_mcp #(
    parameter CLK_FREQ  = 100_000_000,
    parameter SCLK_FREQ = 1_000_000
)(
    input  wire        clk,
    input  wire        rst,           // synchronous, active high

    input  wire        miso,
    output reg         mosi,
    output reg         sclk,
    output reg         cs_n,          // active low

    output reg         result_valid,  // 1-clock pulse when data/result_ch are new
    output reg  [2:0]  result_ch,     // which pot (channel 0..7) this result belongs to
    output reg  [11:0] data
);


    localparam DIV        = CLK_FREQ / (2 * SCLK_FREQ);       // clk cycles per SCLK half period (50)
    localparam GAP_CYCLES = (CLK_FREQ / 1_000_000) * 6 / 10;  // 600 ns CS-high gap (60 at 100 MHz)

    //States
    localparam [2:0] INIT      = 3'd0; // CS low, start SCLK
    localparam [2:0] SEND_MOSI = 3'd1; // start, SGL, D2, D1, D0
    localparam [2:0] HOLD_NULL = 3'd2; // sample/hold clock + null bit (2 SCLK rises)
    localparam [2:0] DATA_IN   = 3'd3; // 12 data bits, MSB first
    localparam [2:0] FINISH    = 3'd4; // stop SCLK, CS high, publish result
    localparam [2:0] GAP       = 3'd5; // CS-high wait (>= 500 ns)

    //Regs
    reg [2:0]  state;
    reg [2:0]  channel;       // D2:D0 of the conversion in progress
    reg [2:0]  mosi_count;    // counts SCLK rises in SEND_MOSI
    reg        hold_count;    // counts SCLK rises in HOLD_NULL
    reg [3:0]  data_count;    // counts SCLK rises in DATA_IN
    reg [11:0] shift_in;
    reg [$clog2(GAP_CYCLES+1)-1:0] gap_cnt;

    reg [$clog2(DIV)-1:0] div_cnt;
    reg        sclk_run;      // 1 = SCLK running, 0 = held low

    // 2-FF synchronizer for MISO
    reg miso_s1, miso_s2;
    always @(posedge clk) begin
        miso_s1 <= miso;
        miso_s2 <= miso_s1;
    end

    // SCLK generator (only block that writes sclk and div_cnt)   
    wire tick = (div_cnt == DIV-1);
    wire rise = tick && !sclk && sclk_run;   // SCLK is about to go 0 -> 1 (sample MISO here)
    wire fall = tick &&  sclk && sclk_run;   // SCLK is about to go 1 -> 0 (change MOSI here)

    always @(posedge clk) begin
        if (rst || !sclk_run) begin
            div_cnt <= 0;
            sclk    <= 1'b0;                 // idle low (SPI mode 0)
        end else if (tick) begin
            div_cnt <= 0;
            sclk    <= ~sclk;
        end else begin
            div_cnt <= div_cnt + 1'b1;
        end
    end

    // FSM (only block that writes everything else)
    always @(posedge clk) begin
        if (rst) begin
            state        <= GAP;
            cs_n         <= 1'b1;
            mosi         <= 1'b0;
            sclk_run     <= 1'b0;
            channel      <= 3'd0;
            mosi_count   <= 3'd0;
            hold_count   <= 1'b0;
            data_count   <= 4'd0;
            gap_cnt      <= 0;
            shift_in     <= 12'd0;
            result_valid <= 1'b0;
            result_ch    <= 3'd0;
            data         <= 12'd0;
        end 
        else begin
            result_valid <= 1'b0;            // default: 1-clock pulse

            case (state)
                INIT: begin
                    cs_n       <= 1'b0;
                    mosi       <= 1'b1;      // start bit is ready before the first rise
                    sclk_run   <= 1'b1;      // first rise comes 500 ns after CS goes low
                    mosi_count <= 3'd0;
                    hold_count <= 1'b0;
                    data_count <= 4'd0;
                    state      <= SEND_MOSI;
                end

                SEND_MOSI: begin
                    if (rise) begin
                        // rise 1..5 sample start, SGL, D2, D1, D0
                        if (mosi_count == 3'd4) state <= HOLD_NULL;
                        else                    mosi_count <= mosi_count + 1'b1;
                    end 
                    else if (fall) begin
                        // load the next bit while SCLK is low
                        case (mosi_count)
                            3'd1:    mosi <= 1'b1;         // Single Ended
                            3'd2:    mosi <= channel[2];   // D2
                            3'd3:    mosi <= channel[1];   // D1
                            3'd4:    mosi <= channel[0];   // D0
                            default: mosi <= 1'b0;
                        endcase
                    end
                end

                HOLD_NULL: begin
                    if (rise) begin
                        // rise 6 = sample/hold, rise 7 = null bit
                        if (hold_count) state <= DATA_IN;
                        else            hold_count <= 1'b1;
                    end else if (fall) begin
                        mosi <= 1'b0;                      // don't care from here on
                    end
                end

                DATA_IN: begin
                    if (rise) begin
                        // rise 8..19 = B11..B0
                        shift_in <= {shift_in[10:0], miso_s2};
                        if (data_count == 4'd11) state <= FINISH;
                        else data_count <= data_count + 1'b1;
                    end
                end

                FINISH: begin
                    if (fall) begin                        // let the last clock pulse finish
                        sclk_run     <= 1'b0;
                        cs_n         <= 1'b1;
                        data         <= shift_in;
                        result_ch    <= channel;
                        result_valid <= 1'b1;
                        channel      <= channel + 1'b1;    // next pot (7 wraps to 0)
                        gap_cnt      <= 0;
                        state        <= GAP;
                    end
                end

                GAP: begin
                    if (gap_cnt == GAP_CYCLES-1) state <= INIT;
                    else                         gap_cnt <= gap_cnt + 1'b1;
                end

                default: state <= GAP;
            endcase
        end
    end

endmodule