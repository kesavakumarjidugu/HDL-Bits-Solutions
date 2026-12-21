module top_module (
    input clk,
    input [7:0] in,
    output [7:0] anyedge
);
    reg [7:0] d1,d2;
    always@(posedge clk) begin
        d1 <= in;
        d2 <= d1;
    end
    assign anyedge = d1 ^ d2;
endmodule
