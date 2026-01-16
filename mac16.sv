// ===============================
// signed 16-bit MAC: y = acc + a*b
// ===============================
module mac16 (
    input  logic signed [15:0] a,
    input  logic signed [15:0] b,
    output logic signed [15:0] y
);
    logic signed [31:0] mult;

    always_comb begin
        mult = a * b;              
        y    = mult[15:0];      
    end
endmodule