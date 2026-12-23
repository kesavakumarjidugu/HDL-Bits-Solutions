module top_module (
    input clk,
    input reset,   // Synchronous active-high reset
    output [3:1] ena,
    output [15:0] q
);
    wire en1 = (q[3:0] == 4'd9);
    wire en2 = (q[7:4] == 4'd9) && en1;
    wire en3 = (q[11:8] == 4'd9) && en2;

    assign ena = {en3, en2, en1};

    bcd_digit u_ones (
        .clk(clk),
        .reset(reset),
        .ena(1'b1),
        .q(q[3:0])
    );

    bcd_digit u_tens (
        .clk(clk),
        .reset(reset),
        .ena(en1),
        .q(q[7:4])
    );

    bcd_digit u_hundreds (
        .clk(clk),
        .reset(reset),
        .ena(en2),
        .q(q[11:8])
    );

    bcd_digit u_thousands (
        .clk(clk),
        .reset(reset),
        .ena(en3),
        .q(q[15:12])
    );
endmodule

module bcd_digit (
    input clk,
    input reset,
    input ena,
    output reg [3:0] q
);
    always @(posedge clk) begin
        if (reset)
            q <= 4'd0;
        else if (ena)
            q <= (q == 4'd9) ? 4'd0 : (q + 4'd1);
    end
endmodule
