// mult_array.v
// 4-bit x 4-bit unsigned array multiplier
// 16 AND gates, 12 full adders, 16 flip-flops, 2-cycle latency

module mult_array (
    input  wire       clk,
    input  wire       rst_n,
    input  wire [3:0] a,
    input  wire [3:0] b,
    output reg  [7:0] p
);

    // Input registers (4 + 4 = 8 flip-flops)
    reg [3:0] a_reg;
    reg [3:0] b_reg;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            a_reg <= 4'b0000;
            b_reg <= 4'b0000;
        end else begin
            a_reg <= a;
            b_reg <= b;
        end
    end

    // Partial products (16 AND gates)
    wire [3:0] pp0;
    wire [3:0] pp1;
    wire [3:0] pp2;
    wire [3:0] pp3;

    assign pp0[0] = a_reg[0] & b_reg[0];
    assign pp0[1] = a_reg[1] & b_reg[0];
    assign pp0[2] = a_reg[2] & b_reg[0];
    assign pp0[3] = a_reg[3] & b_reg[0];

    assign pp1[0] = a_reg[0] & b_reg[1];
    assign pp1[1] = a_reg[1] & b_reg[1];
    assign pp1[2] = a_reg[2] & b_reg[1];
    assign pp1[3] = a_reg[3] & b_reg[1];

    assign pp2[0] = a_reg[0] & b_reg[2];
    assign pp2[1] = a_reg[1] & b_reg[2];
    assign pp2[2] = a_reg[2] & b_reg[2];
    assign pp2[3] = a_reg[3] & b_reg[2];

    assign pp3[0] = a_reg[0] & b_reg[3];
    assign pp3[1] = a_reg[1] & b_reg[3];
    assign pp3[2] = a_reg[2] & b_reg[3];
    assign pp3[3] = a_reg[3] & b_reg[3];

    // Row 0
    // p[0] bit = pp0[0]
    // passes down r0 = {1'b0, pp0[3], pp0[2], pp0[1]}
    wire [3:0] r0;
    assign r0 = {1'b0, pp0[3], pp0[2], pp0[1]};

    // Row 1 (4 full adders)
    wire [3:0] s1;
    wire [4:0] c1;
    assign c1[0] = 1'b0;

    genvar j1;
    generate
        for (j1 = 0; j1 < 4; j1 = j1 + 1) begin : row1_fa
            full_adder fa1 (
                .a(pp1[j1]),
                .b(r0[j1]),
                .cin(c1[j1]),
                .sum(s1[j1]),
                .cout(c1[j1+1])
            );
        end
    endgenerate

    // passes down r1 = {c1[4], s1[3], s1[2], s1[1]}
    wire [3:0] r1;
    assign r1 = {c1[4], s1[3], s1[2], s1[1]};

    // Row 2 (4 full adders)
    wire [3:0] s2;
    wire [4:0] c2;
    assign c2[0] = 1'b0;

    genvar j2;
    generate
        for (j2 = 0; j2 < 4; j2 = j2 + 1) begin : row2_fa
            full_adder fa2 (
                .a(pp2[j2]),
                .b(r1[j2]),
                .cin(c2[j2]),
                .sum(s2[j2]),
                .cout(c2[j2+1])
            );
        end
    endgenerate

    // passes down r2 = {c2[4], s2[3], s2[2], s2[1]}
    wire [3:0] r2;
    assign r2 = {c2[4], s2[3], s2[2], s2[1]};

    // Row 3 (4 full adders)
    wire [3:0] s3;
    wire [4:0] c3;
    assign c3[0] = 1'b0;

    genvar j3;
    generate
        for (j3 = 0; j3 < 4; j3 = j3 + 1) begin : row3_fa
            full_adder fa3 (
                .a(pp3[j3]),
                .b(r2[j3]),
                .cin(c3[j3]),
                .sum(s3[j3]),
                .cout(c3[j3+1])
            );
        end
    endgenerate

    // Combinational product before output register
    wire [7:0] p_comb;
    assign p_comb = {c3[4], s3[3], s3[2], s3[1], s3[0], s2[0], s1[0], pp0[0]};

    // Output register (8 flip-flops)
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            p <= 8'b00000000;
        end else begin
            p <= p_comb;
        end
    end

endmodule
