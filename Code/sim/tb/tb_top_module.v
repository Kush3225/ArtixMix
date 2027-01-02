`timescale 1ns/1ps
/*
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
    output out,

    //Test Signal
    output signed [23:0]out_test
    
);
*/

// iverilog -o top_module .\rtl\*.v .\rtl\protocols\*.v .\rtl\eq\*.v .\sim\tb\tb_top_module.v
// Self-checking testbench for top_module. Run from the Code folder.
// Stereo: input is interleaved L, R, L, R ...
// Path: input_song.txt -> UART -> audio chain -> I2S pin -> output_song_left/right.txt
// Without input_song.txt it uses 200 internally generated stereo pairs. +vcd dumps waves.
module tb_top_module;

    reg clk = 0, pclk = 0, rst = 1;
    reg in_uart_rx = 1, in_spi_mcp = 0;
    wire out_config, sclk, cs_bar, lrclk, bclk, out;

    top_module uut(
        .clk(clk), .rst(rst), .in_uart_rx(in_uart_rx), .in_spi_mcp(in_spi_mcp),
        .out_config(out_config), .sclk(sclk), .cs_bar(cs_bar),
        .pclk(pclk), .lrclk(lrclk), .bclk(bclk), .out(out)
    );

    always #5       clk  = ~clk;      // 100 MHz
    always #29.5257 pclk = ~pclk;     // 16.9344 MHz

    // ---------------- scoreboard ----------------
    integer checks = 0, errors = 0;
    task check(input ok, input [383:0] msg);
        begin
            checks = checks + 1;
            if (ok !== 1'b1) begin
                errors = errors + 1;
                if (errors <= 10) $display("FAIL @%0t ps: %0s", $time, msg);
            end
        end
    endtask

    // ---------------- MCP3208 model ----------------
    reg [11:0] pot [0:7];
    integer nclk = 0;
    reg [3:0] cmd;
    reg [11:0] adc_word;

    always @(negedge cs_bar) nclk = 0;
    always @(posedge sclk) if (cs_bar === 1'b0) begin
        nclk = nclk + 1;
        if (nclk > 1 && nclk <= 5) cmd = {cmd[2:0], out_config};
        if (nclk == 5) adc_word = pot[cmd[2:0]];
    end
    always @(negedge sclk) begin
        if (cs_bar === 1'b0 && nclk >= 7 && nclk <= 18) in_spi_mcp <= adc_word[18 - nclk];
        else in_spi_mcp <= 1'b0;
    end

    // ---------------- reference model ----------------
    // Same DSP modules, fed directly: checks the integration, not the filter maths.
    reg signed [15:0] sent = 0;
    wire signed [23:0] ref_atten, ref_vol, ref_left, ref_right;
    reg is_right = 0;                   // channel of the sample being sent
    atten       r_atten(.in_laptop(sent), .out_atten(ref_atten));
    vol_control r_vol(.in_atten(ref_atten), .in_adc_vol_control(pot[0]), .out_vol(ref_vol));
    eq_top      r_eq_l(.clk(clk), .rst(rst), .sample_en(uut.sample_en & ~is_right), .in_vol_control(ref_vol),
                       .in_adc_lpf_amp(pot[1]), .in_adc_bpf_amp(pot[2]), .in_adc_hpf_amp(pot[3]),
                       .out_eq(ref_left));
    eq_top      r_eq_r(.clk(clk), .rst(rst), .sample_en(uut.sample_en & is_right), .in_vol_control(ref_vol),
                       .in_adc_lpf_amp(pot[1]), .in_adc_bpf_amp(pot[2]), .in_adc_hpf_amp(pot[3]),
                       .out_eq(ref_right));

    integer n_sent = 0, applied_l = 0, applied_r = 0;     // n_sent counts stereo pairs
    always @(posedge clk) if (!rst && uut.sample_en === 1'b1) begin
        if (is_right) applied_r <= applied_r + 1;
        else          applied_l <= applied_l + 1;
        check(uut.out_uart_rx === sent, "UART received the wrong sample");
    end

    // ---------------- UART sender (2 Mbaud, low byte first) ----------------
    task send_byte(input [7:0] b);
        integer i;
        begin
            in_uart_rx = 0; #500;
            for (i = 0; i < 8; i = i + 1) begin in_uart_rx = b[i]; #500; end
            in_uart_rx = 1; #1000;          // stop bit + one idle bit
        end
    endtask

    // ---------------- I2S receiver ----------------
    integer fl, fr;
    reg [23:0] shift = 0, exp_l = 0, exp_r = 0;
    reg lr_prev = 0;
    integer idx_l = 0, idx_r = 0, done_l = 0, done_r = 0;

    // what each slot should carry, noted when the slot begins
    always @(negedge lrclk) if (!rst) begin exp_l = ref_left;  idx_l = applied_l; end
    always @(posedge lrclk) if (!rst) begin exp_r = ref_right; idx_r = applied_r; end

    always @(posedge bclk) if (!rst) begin
        shift = {shift[22:0], out};
        if (lrclk !== lr_prev) begin        // this bit was the previous word's LSB
            if (lr_prev === 1'b0 && idx_l == done_l + 1) begin
                check(shift === exp_l, "LEFT output differs from reference");
                $fwrite(fl, "%b\n", shift);
                done_l = idx_l;
            end
            if (lr_prev === 1'b1 && idx_r == done_r + 1) begin
                check(shift === exp_r, "RIGHT output differs from reference");
                $fwrite(fr, "%b\n", shift);
                done_r = idx_r;
            end
            lr_prev = lrclk;
        end
    end

    // ---------------- stimulus ----------------
    integer fin, k;
    reg [15:0] word, word_r;
    reg have;

    initial begin
        if ($test$plusargs("vcd")) begin
            $dumpfile("top_module.vcd");
            $dumpvars(0, tb_top_module);
        end
        pot[0] = 12'h800;   // volume
        pot[1] = 12'h800;   // LPF
        pot[2] = 12'h800;   // BPF
        pot[3] = 12'h800;   // HPF
        
        fin = $fopen("input_song.txt", "r");
        fl  = $fopen("output_song_left.txt", "w");
        fr  = $fopen("output_song_right.txt", "w");
        if (fin == 0) $display("input_song.txt not found, using internal samples");

        repeat (20) @(negedge clk);
        rst = 0;

        // let the SPI master read all the pots first
        #400_000;
        check(uut.in_adc_vol_control === pot[0], "SPI: volume pot wrong");
        check(uut.in_adc_lpf_amp     === pot[1], "SPI: LPF pot wrong");
        check(uut.in_adc_bpf_amp     === pot[2], "SPI: BPF pot wrong");
        check(uut.in_adc_hpf_amp     === pot[3], "SPI: HPF pot wrong");

        k = 0;
        have = 1;
        while (have) begin
            if (fin != 0) begin
                have = ($fscanf(fin, "%b\n", word) == 1);
                if (have) have = ($fscanf(fin, "%b\n", word_r) == 1);
            end
            else begin
                have   = (k < 200);
                word   = $urandom_range(0, 16000) - 8000;
                word_r = $urandom_range(0, 16000) - 8000;
            end
            if (have) begin
                @(posedge lrclk);           // one stereo pair per frame
                is_right = 0;
                sent = word;
                send_byte(word[7:0]);
                send_byte(word[15:8]);
                is_right = 1;
                sent = word_r;
                send_byte(word_r[7:0]);
                send_byte(word_r[15:8]);
                n_sent = n_sent + 1;
                k = k + 1;
            end
        end

        repeat (3) @(posedge lrclk);
        check(applied_l == n_sent && applied_r == n_sent, "sample_en count differs from samples sent");
        check(done_l == n_sent, "missing LEFT samples");
        check(done_r == n_sent, "missing RIGHT samples");

        $fclose(fl);
        $fclose(fr);
        $display("stereo pairs = %0d, checks = %0d, errors = %0d", n_sent, checks, errors);
        $display("%0s", (errors == 0) ? "ALL TESTS PASSED" : "TESTS FAILED");
        $finish;
    end

endmodule