// full_adder.v
// 1-bit full adder using assign statements
// Ports: a, b, cin (inputs) and sum, cout (outputs)

module full_adder (
    input  wire a,
    input  wire b,
    input  wire cin,
    output wire sum,
    output wire cout
);

    assign sum  = a ^ b ^ cin;
    assign cout = (a & b) | (b & cin) | (a & cin);

endmodule
