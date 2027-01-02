//Date - 29 - 12 - 26
module top_module (
    // General Signals
    input clk,
    input rst,

    //UART Signals
    input in_uart_rx,

    //SPI Signals
    input in_spi_mcp,
    output out_config,
    output sclk,
    output cs_bar,

    //I2S Signals
    input pclk,
    output lrclk,
    output bclk,
    output out
    
);
    //UART Signals
    wire sample_en;
    wire signed [15:0]out_uart_rx;

    //Audio Chain Signals
    wire signed [23:0]out_left, out_right;

    //SPI Signals
    wire [7:0]flag;
    wire [11:0]in_adc_vol_control, in_adc_lpf_amp, in_adc_bpf_amp, in_adc_hpf_amp, fifo_4, fifo_5, fifo_6, fifo_7;

    //I2S signals 
    wire sample_req;

    uart_rx u_uart_rx(
        .clk(clk),
        .rst(rst),
        .in(in_uart_rx),
        .flag_sample_ready(sample_en),
        .stack(out_uart_rx)
    );

    audio_chain u_audio_chain(
        .clk(clk),
        .rst(rst),
        .sample_en(sample_en),
        .in_laptop(out_uart_rx),
        .in_adc_vol_control(in_adc_vol_control),
        .in_adc_lpf_amp(in_adc_lpf_amp),
        .in_adc_bpf_amp(in_adc_bpf_amp),
        .in_adc_hpf_amp(in_adc_hpf_amp),
        .out_left(out_left),
        .out_right(out_right)
    );

    spi_mcp u_spi_mcp(
        .clk(clk),
        .rst(rst),
        .sclk(sclk),
        .cs_bar(cs_bar),
        .out_config(out_config),
        .in(in_spi_mcp),
        .flag(flag),
        .fifo_0(in_adc_vol_control),
        .fifo_1(in_adc_lpf_amp),
        .fifo_2(in_adc_bpf_amp),
        .fifo_3(in_adc_hpf_amp),
        .fifo_4(fifo_4),
        .fifo_5(fifo_5),
        .fifo_6(fifo_6),
        .fifo_7(fifo_7)
    );

    i2s_pcm u_i2s_pcm(
        .pclk(pclk),
        .rst(rst),
        .in_left(out_left),
        .in_right(out_right),
        .lrclk(lrclk),
        .bclk(bclk),
        .out(out),
        .sample_req(sample_req)
    );


    
endmodule