`timescale 1ns/1ps

module tb_i2s_pcm;

    localparam real HALF_PERIOD = 29.5257;      // 16.9344 MHz

    reg clk = 0;
    reg rst = 1;
    reg [23:0] in = 0;
    wire lrclk, bclk, out, sample_req;

    i2s_pcm uut (.clk(clk), .rst(rst), .in(in), .lrclk(lrclk),
                 .bclk(bclk), .out(out), .sample_req(sample_req));

    always #(HALF_PERIOD) clk = ~clk;

    // ---------------- scoreboard ----------------
    integer checks = 0, errors = 0, shown = 0, at_start = 0;

    task check(input ok, input [383:0] msg);
        begin
            checks = checks + 1;
            if (ok !== 1'b1) begin
                errors = errors + 1;
                shown  = shown + 1;
                if (shown <= 4) $display("  FAIL @%0t ps: %0s", $time, msg);
            end
        end
    endtask

    task begin_test(input [383:0] name);
        begin $display("TEST: %0s", name); at_start = errors; shown = 0; end
    endtask

    task end_test;
        begin
            if (errors == at_start) $display("  PASS");
            else $display("  FAILED (%0d errors)", errors - at_start);
        end
    endtask

    // ---------------- source model ----------------
    // mode 0: new value at the start of each channel word (serializer alone)
    // mode 1: new value 'latency' clocks after each sample_req
    integer mode = 0, latency = 1;
    reg [23:0] hist [0:3];                      // most recent samples issued
    integer issued = 0, last_idx = -1;

    task new_sample;
        reg [23:0] v;
        begin
            v = $urandom;
            hist[3] = hist[2]; hist[2] = hist[1]; hist[1] = hist[0]; hist[0] = v;
            in <= v;
            issued = issued + 1;
        end
    endtask

    always @(lrclk) if (!rst && mode == 0) new_sample;

    always @(posedge clk) if (!rst && mode == 1 && sample_req === 1'b1) begin
        repeat (latency - 1) @(posedge clk);
        new_sample;
    end

    // ---------------- I2S receiver (samples on BCK rising edge) -------------
    reg [23:0] shift;
    reg        lr_prev;
    integer    nbits, edges, words, i, idx;

    always @(posedge bclk) if (!rst) begin
        shift = {shift[22:0], out};
        nbits = nbits + 1;
        if (lrclk !== lr_prev) begin            // this bit is the previous word's LSB
            edges = edges + 1;
            if (edges > 1) begin
                check(nbits == 24, "word is not 24 BCK long");
                words = words + 1;
                idx = -1;                       // which sample was this word?
                for (i = 3; i >= 0; i = i - 1)
                    if (shift === hist[i]) idx = issued - i;
                check(idx >= 0, "word is a mix of two samples");
                if (idx >= 0 && last_idx >= 0)
                    check(idx == last_idx + 1, "sample repeated or skipped");
                last_idx = idx;
            end
            nbits   = 0;
            lr_prev = lrclk;
        end
    end

    // ---------------- clock and request timing ----------------
    integer cyc = 0, last_bfall = -1, last_lfall = -1, reqs = 0, frames = 0;
    reg seen_edge = 0;
    reg b_d, l_d, o_d, r_d;

    always @(negedge clk) begin
        if (rst) begin
            last_bfall = -1; last_lfall = -1; reqs = 0;
        end
        else begin
            cyc = cyc + 1;

            if ((out !== o_d || lrclk !== l_d) && cyc > 1)
                check(b_d === 1'b1 && bclk === 1'b0,
                      "data or LRCK changed away from BCK falling edge");

            if (b_d === 1'b1 && bclk === 1'b0) begin
                if (last_bfall >= 0) check(cyc - last_bfall == 8, "BCK period is not 8 clk");
                last_bfall = cyc;
            end

            if (sample_req === 1'b1) begin
                reqs = reqs + 1;
                check(r_d !== 1'b1, "sample_req wider than one clock");
            end

            if (l_d === 1'b1 && lrclk === 1'b0) begin
                if (last_lfall >= 0) begin
                    frames = frames + 1;
                    check(cyc - last_lfall == 384, "LRCK period is not 384 clk");
                end
                last_lfall = cyc;
            end

            if (lrclk !== l_d && cyc > 1) begin
                if (seen_edge) check(reqs == 1, "not exactly one sample_req per channel");
                seen_edge = 1;
                reqs = 0;
            end
        end
        b_d = bclk; l_d = lrclk; o_d = out; r_d = sample_req;
    end

    // ---------------- tests ----------------
    task run(input integer m, input integer lat);
        integer k;
        begin
            rst = 1;
            mode = m; latency = lat;
            repeat (50) @(negedge clk);
            shift = 0; nbits = 0; edges = 0; words = 0;
            issued = 0; last_idx = -1; seen_edge = 0;
            lr_prev = 0; cyc = 0; b_d = 0; l_d = 0; o_d = 0; r_d = 0;
            in = 24'hA73C5E;
            hist[0] = in; hist[1] = 24'bx; hist[2] = 24'bx; hist[3] = 24'bx;
            rst = 0;
            repeat (384 * 50) @(negedge clk);
            check(words > 90, "too few words received");
        end
    endtask

    initial begin
        $dumpfile("i2s_pcm.vcd");
        $dumpvars(0, tb_i2s_pcm);

        begin_test("clocks, I2S format, sample_req rate");
        run(0, 1);
        end_test;

        begin_test("source answers sample_req in 1 clk");
        run(1, 1);
        end_test;

        begin_test("source answers sample_req in 20 clk");
        run(1, 20);
        end_test;

        $display("--------------------------------");
        $display("checks = %0d, errors = %0d", checks, errors);
        $display("%0s", (errors == 0) ? "ALL TESTS PASSED" : "TESTS FAILED");
        $finish;
    end

endmodule