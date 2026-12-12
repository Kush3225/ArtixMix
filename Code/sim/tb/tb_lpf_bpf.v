`timescale 1ns/1ps

module tb_lpf_bpf;

    reg clk;
    reg rst;
    reg sample_en;
    reg signed [23:0] in;
    wire signed [23:0] out;

    integer infile;
    integer outfile;
    reg [23:0] sample;

    lpf_bpf dut (
        .clk(clk),
        .rst(rst),
        .sample_en(sample_en),
        .in(in),
        .out(out)
    );

    // Clock: 100 MHz
    always #5 clk = ~clk;

    initial begin
        clk = 0;
        rst = 1;
        sample_en = 0;
        in  = 0;

        infile  = $fopen("input_lpf_bpf.txt", "r");
        outfile = $fopen("output_lpf_bpf.txt", "w");

        if (infile == 0) begin
            $display("ERROR: Could not open input.txt");
            $finish;
        end

        if (outfile == 0) begin
            $display("ERROR: Could not open output.txt");
            $finish;
        end

        repeat (2) @(posedge clk);
        @(negedge clk) rst = 0;

        // Read 24-bit binary samples
        while ($fscanf(infile, "%b\n", sample) == 1) begin
            @(negedge clk);
            in = sample;
            sample_en = 1;
            @(posedge clk);
            #1;
            $fwrite(outfile, "%b\n", out);
        end

        $fclose(infile);
        $fclose(outfile);

        $display("Simulation completed.");
        $finish;
    end

endmodule