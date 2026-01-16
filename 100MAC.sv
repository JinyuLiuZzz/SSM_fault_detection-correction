// ============================================
// parallel 100 MAC 
// ============================================
module pack100mac #(
    parameter int N = 100
) (
    input  logic signed [15:0] a   [N],
    input  logic signed [15:0] b   [N],
    output logic signed [15:0] out16
);

    logic signed [15:0] y [N];

    genvar i;
    for (i = 0; i < N; i++) begin
        mac16 u_mac16 (
            .a   (a[i]),
            .b   (b[i]),
            .y   (y[i])
        );
    end

    logic signed [31:0] sum_all;
    integer k;

    always_comb begin
        sum_all = 'd0;
        for (k = 0; k < N; k++) begin
            sum_all += {{16{y[k][15]}}, y[k]};  
        end
        out16 = sum_all[15:0]; 
    end

endmodule
