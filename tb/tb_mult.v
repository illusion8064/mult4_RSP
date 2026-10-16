`timescale 1ns / 1ps

module tb_mult;
    reg clk;
    reg rst_n;
    reg [3:0] a;
    reg [3:0] b;
    wire [7:0] p;

    integer i, j;
    integer errors;
    reg [7:0] expected_p;

    // Instantiate DUT
    mult_array dut (
        .clk(clk),
        .rst_n(rst_n),
        .a(a),
        .b(b),
        .p(p)
    );

    // Clock generation: 10 ns period
    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        // Waveform dump
        $dumpfile("mult.vcd");
        $dumpvars(0, tb_mult);

        errors = 0;
        a = 4'd0;
        b = 4'd0;
        rst_n = 1'b0;

        // Hold rst_n low for the first 2 cycles (20 ns)
        #20;
        @(negedge clk);
        rst_n = 1'b1;

        // Test all 256 input combinations
        for (i = 0; i < 16; i = i + 1) begin
            for (j = 0; j < 16; j = j + 1) begin
                @(negedge clk);
                a = i[3:0];
                b = j[3:0];
                expected_p = a * b;

                // Wait for the 2-cycle latency:
                // Cycle 1: a and b captured into input registers
                @(posedge clk);
                // Cycle 2: combinational product captured into output register p
                @(posedge clk);
                #2; // Small delay to allow register output to stabilize (also supports unit delay in gate-level simulation)

                if (p !== expected_p) begin
                    $display("ERROR: a=%0d, b=%0d, expected p=%0d, got p=%0d at time %0t", a, b, expected_p, p, $time);
                    errors = errors + 1;
                end
            end
        end

        // Wait a few cycles
        #20;

        // Final summary line format strictly as specified in Section 6
        if (errors == 0) begin
            $display("PASS: 256 vectors checked, 0 errors");
        end else begin
            $display("FAIL: 256 vectors checked, %0d errors", errors);
        end

        $finish;
    end

endmodule
