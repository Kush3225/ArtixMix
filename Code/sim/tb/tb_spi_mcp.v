`timescale 1ns/1ps

module tb_spi_mcp;

    reg clk = 0;
    reg rst = 1;
    reg in  = 1'bx;
    wire sclk, cs_bar, out_config;
    wire [7:0]  flag;
    wire [11:0] fifo_0, fifo_1, fifo_2, fifo_3, fifo_4, fifo_5, fifo_6, fifo_7;

    spi_mcp uut (
        .clk(clk),
        .rst(rst),
        .in(in),
        .flag(flag),
        .out_config(out_config),
        .fifo_0(fifo_0),
        .fifo_1(fifo_1),
        .fifo_2(fifo_2),
        .fifo_3(fifo_3),
        .fifo_4(fifo_4),
        .fifo_5(fifo_5),
        .fifo_6(fifo_6),
        .fifo_7(fifo_7),
        .sclk(sclk),
        .cs_bar(cs_bar)
    );

    always #5 clk = ~clk;                       // 100 MHz

    // ---------------- scoreboard ----------------
    integer checks = 0, errors = 0;

    task check(input ok, input [319:0] msg);
        begin
            checks = checks + 1;
            if (ok !== 1'b1) begin
                errors = errors + 1;
                if (errors <= 30) $display("  FAIL @%0t ps: %0s", $time, msg);
            end
        end
    endtask

    task check_val(input [11:0] got, input [11:0] exp, input [319:0] msg);
        begin
            checks = checks + 1;
            if (got !== exp) begin
                errors = errors + 1;
                if (errors <= 30)
                    $display("  FAIL @%0t ps: %0s: got %h, expected %h",
                             $time, msg, got, exp);
            end
        end
    endtask

    function [11:0] dut_fifo(input integer ch);
        case (ch)
            0: dut_fifo = fifo_0;  1: dut_fifo = fifo_1;
            2: dut_fifo = fifo_2;  3: dut_fifo = fifo_3;
            4: dut_fifo = fifo_4;  5: dut_fifo = fifo_5;
            6: dut_fifo = fifo_6;  default: dut_fifo = fifo_7;
        endcase
    endfunction

    // ---------------- MCP3208 model ----------------
    integer nclk = 0, conversions = 0;
    reg [3:0]  cmd;                              // {SGL, D2, D1, D0}
    reg [11:0] sample;
    reg [11:0] value_of [0:7];                   // last value sent per channel
    integer    next_ch = 0;                      // channel expected next
    reg        aborted = 0;
    time       last_rise = 0, cs_high_at = 0;

    function [11:0] pattern(input integer n);
        case (n)
            0: pattern = 12'h000;  1: pattern = 12'hFFF;
            2: pattern = 12'hAAA;  3: pattern = 12'h555;
            4: pattern = 12'h800;  5: pattern = 12'h001;
            default: pattern = $urandom;
        endcase
    endfunction

    always @(negedge cs_bar) begin
        nclk    = 0;
        aborted = 0;
        if (cs_high_at != 0)
            check($time - cs_high_at >= 500, "CS high time under 500 ns");
    end

    always @(posedge sclk) if (cs_bar === 1'b0) begin
        nclk = nclk + 1;
        if (nclk > 1) check($time - last_rise == 1000, "SCLK period is not 1 us");
        last_rise = $time;

        if (nclk == 1)
            check(out_config === 1'b1, "start bit missing");
        else if (nclk <= 5)
            cmd = {cmd[2:0], out_config};

        if (nclk == 5) begin
            check(cmd[3] === 1'b1, "SGL/DIFF bit is not 1");
            check_val(cmd[2:0], next_ch, "wrong channel address");
            sample = pattern(conversions);
            conversions = conversions + 1;
            value_of[cmd[2:0]] = sample;
        end
    end

    // DOUT changes on falling edges; x whenever the ADC is not driving data
    always @(negedge sclk) begin
        if (cs_bar !== 1'b0)                in <= 1'bx;
        else if (nclk == 6)                 in <= 1'b0;             // null bit
        else if (nclk >= 7 && nclk <= 18)   in <= sample[18 - nclk];
        else                                in <= 1'bx;
    end

    always @(posedge cs_bar) begin
        cs_high_at = $time;
        if (!rst && !aborted && nclk != 0)
            check(nclk == 19, "frame is not 19 SCLK cycles");
    end

    // ---------------- output checker ----------------
    reg [11:0] shadow [0:7];                     // what each fifo should hold
    reg [7:0]  flag_prev = 0;
    time       flag_at;
    integer    n, results = 0;

    always @(negedge clk) begin
        if (!rst && flag !== flag_prev) begin
            if (flag !== 8'b0) begin
                flag_at = $time;
                check(flag_prev === 8'b0, "flag changed without clearing");
                check_val(flag, 8'b1 << next_ch, "wrong flag bit");
                check_val(dut_fifo(next_ch), value_of[next_ch], "wrong data");
                shadow[next_ch] = value_of[next_ch];
                for (n = 0; n < 8; n = n + 1)
                    check_val(dut_fifo(n), shadow[n], "a fifo holds the wrong value");
                next_ch = (next_ch + 1) % 8;
                results = results + 1;
            end
            else
                check($time - flag_at == 1000, "flag width is not 100 clocks");
        end
        flag_prev = flag;
    end

    // ---------------- stimulus ----------------
    task do_reset;
        integer k;
        begin
            aborted = 1;
            rst = 1;
            repeat (5) @(negedge clk);
            check(cs_bar === 1'b1, "CS not high during reset");
            check(sclk === 1'b0,   "SCLK not low during reset");
            check(flag === 8'b0,   "flag not cleared by reset");
            for (k = 0; k < 8; k = k + 1) begin
                check_val(dut_fifo(k), 12'h000, "fifo not cleared by reset");
                shadow[k] = 0;
            end
            next_ch    = 0;
            flag_prev  = 0;
            cs_high_at = 0;
            rst = 0;
        end
    endtask

    initial begin
        $dumpfile("spi_mcp.vcd");
        $dumpvars(0, tb_spi_mcp);

        $display("TEST: 5 full rounds of all 8 channels");
        do_reset;
        wait (results == 40);
        repeat (200) @(negedge clk);

        $display("TEST: reset in the middle of a frame");
        wait (cs_bar === 1'b0 && nclk == 10);
        do_reset;
        wait (results == 49);
        repeat (200) @(negedge clk);

        $display("--------------------------------");
        $display("results = %0d, checks = %0d, errors = %0d", results, checks, errors);
        $display("%0s", (errors == 0) ? "ALL TESTS PASSED" : "TESTS FAILED");
        $finish;
    end

    // watchdog: catches a flag that never arrives
    initial begin
        #3_000_000;
        $display("TESTS FAILED: timeout after %0d results, %0d errors", results, errors);
        $finish;
    end

endmodule