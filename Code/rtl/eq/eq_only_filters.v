module eq_of (
    input clk,
    input rst,
    input sample_en,
    input signed [23:0]in_vol_control, //From Vol_Control
    output signed [23:0]out_eq // To Distortion
);

    wire signed [23:0] out_lpf, out_hpf, out_hpf_bpf, out_lpf_bpf; //Outputs from filters
    
    wire signed [23:0] out_bpf; //Outputs from Filters after Amps

    reg signed [23:0] out_lpf_delayed, out_hpf_delayed;

    lpf lpf(.clk(clk), .rst(rst), .sample_en(sample_en), .in(in_vol_control), .out(out_lpf));
    hpf hpf(.clk(clk), .rst(rst), .sample_en(sample_en), .in(in_vol_control), .out(out_hpf));

    hpf_bpf hpf_bpf(.clk(clk), .rst(rst), .sample_en(sample_en), .in(in_vol_control), .out(out_hpf_bpf));
    lpf_bpf lpf_bpf(.clk(clk), .rst(rst), .sample_en(sample_en), .in(out_hpf_bpf), .out(out_lpf_bpf));

    assign out_bpf = out_lpf_bpf;

        always @(posedge clk) begin
        if (rst) begin
            out_lpf_delayed <= 24'sd0;
            out_hpf_delayed <= 24'sd0;
        end
        else if (sample_en) begin
            out_lpf_delayed <= out_lpf;
            out_hpf_delayed <= out_hpf;
        end
    end

    assign out_eq = out_lpf_delayed + out_bpf + out_hpf_delayed;
    
endmodule



