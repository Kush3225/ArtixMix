`timescale 1ns/1ps

module tb_uart_rx;

    localparam CLK_NS = 10;
    localparam BIT_NS = 500;          // 50 clocks per bit

    reg clk = 0;
    reg rst = 1;
    reg in  = 1;
    wire flag_sample_ready;
    wire [15:0] stack;

    uart_rx uut (.clk(clk), .rst(rst), .in(in), .flag_sample_ready(flag_sample_ready), .stack(stack));

    always #(CLK_NS/2) clk = ~clk;

    // ---------------- scoreboard ----------------
    reg [15:0] expected [0:1023];
    integer wr = 0, rd = 0;
    integer checks = 0, errors = 0;
    reg flag_prev = 0;

    task check(input ok, input [319:0] msg);
        begin
            checks = checks + 1;
            if (ok !== 1'b1) begin
                errors = errors + 1;
                $display("  FAIL @%0t ns: %0s", $time, msg);
            end
        end
    endtask

    // Sample on negedge so DUT outputs have settled
    always @(negedge clk) begin
        if (flag_sample_ready === 1'b1) begin
            check(!flag_prev, "flag wider than one clock");
            if (rd == wr)
                check(0, "unexpected flag");
            else begin
                checks = checks + 1;
                if (stack !== expected[rd]) begin
                    errors = errors + 1;
                    $display("  FAIL @%0t ns: got %h, expected %h",
                             $time, stack, expected[rd]);
                end
                rd = rd + 1;
            end
        end
        flag_prev = flag_sample_ready;
    end

    // ---------------- drivers ----------------
    task send_byte(input [7:0] data, input integer bit_ns);
        integer i;
        begin
            in = 0;                              // start
            #(bit_ns);
            for (i = 0; i < 8; i = i + 1) begin  // data, LSB first
                in = data[i];
                #(bit_ns);
            end
            in = 1;                              // stop
            #(bit_ns);
        end
    endtask

    // gap = idle time after each byte, in ns
    task send_word(input [15:0] word, input integer bit_ns, input integer gap);
        begin
            expected[wr] = word;
            wr = wr + 1;
            send_byte(word[7:0],  bit_ns);
            #(gap);
            send_byte(word[15:8], bit_ns);
            #(gap);
        end
    endtask

    task do_reset;
        begin
            rst = 1;
            in  = 1;
            repeat (5) @(negedge clk);
            check(stack === 16'h0000,       "stack not cleared by reset");
            check(flag_sample_ready === 0,  "flag not cleared by reset");
            rst = 0;
            #(2*BIT_NS);
        end
    endtask

    // Every test starts from reset so one failure cannot spill into the next
    integer errors_at_start;
    task begin_test(input [319:0] name);
        begin
            $display("TEST: %0s", name);
            errors_at_start = errors;
            do_reset;
        end
    endtask

    task end_test;
        begin
            #(3*BIT_NS);
            check(rd == wr, "missing flag: word never received");
            rd = wr;                             // discard leftovers
            $display("  %0s", (errors == errors_at_start) ? "PASS" : "FAILED");
        end
    endtask

    // ---------------- tests ----------------
    integer i;

    initial begin
        $dumpfile("uart_rx.vcd");
        $dumpvars(0, tb_uart_rx);

        begin_test("corner patterns");
        send_word(16'h0000, BIT_NS, BIT_NS);
        send_word(16'hFFFF, BIT_NS, BIT_NS);
        send_word(16'hAA55, BIT_NS, BIT_NS);
        send_word(16'h8001, BIT_NS, BIT_NS);
        end_test;

        begin_test("random words with idle gaps");
        for (i = 0; i < 20; i = i + 1)
            send_word($urandom, BIT_NS, 20 + ($urandom % 1000));
        end_test;

        begin_test("short glitch is rejected");
        in = 0; #(10*CLK_NS); in = 1;
        #(3*BIT_NS);
        send_word(16'h1234, BIT_NS, BIT_NS);
        end_test;

        begin_test("reset in the middle of a word");
        send_byte(8'hDE, BIT_NS);
        in = 0; #(4*BIT_NS);
        do_reset;
        send_word(16'hBEEF, BIT_NS, BIT_NS);
        end_test;

        $display("--------------------------------");
        $display("checks = %0d, errors = %0d", checks, errors);
        $display("%0s", (errors == 0) ? "ALL TESTS PASSED" : "TESTS FAILED");
        $finish;
    end

    // watchdog
    initial begin
        #5_000_000;
        $display("TESTS FAILED: timeout");
        $finish;
    end


endmodule