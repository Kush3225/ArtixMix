//Date - 14 - 10 - 2026

//LPF - 20Hz to 250Hz
//BPF - 250Hz to 4KHz
//HPF - 4KHz to 20KHz



//BPF - 250Hz to 4KHz 
module bpf (
    input clk,
    input rst,
    input sample_en,
    input  signed [23:0] in,       // Q1.23
    output signed [23:0] out   // Q1.23
);

    wire [23:0]out_hpf_bpf;

    hpf_bpf hpf_bpf(.clk(clk), .rst(rst), .sample_en(sample_en), .in(in), .out(out_hpf_bpf));
    lpf_bpf lpf_bpf(.clk(clk), .rst(rst), .sample_en(sample_en), .in(out_hpf_bpf), .out(out));

endmodule