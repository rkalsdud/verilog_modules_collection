`timescale 1ns / 1ps
module test();

wire [7:0] Q;
reg A1, A2, clk, reset;

initial begin
    A1=1'b0;
    A2=1'b0;
    clk=1'b0;
    reset=1'b0;
end

shiftReg temp(
    .A1(A1), .A2(A2), .clk(clk), .reset(reset),
    .Q(Q)
);

always #7 clk=~clk;
always #13 A1=~A1;
always #17 A2=~A2;
initial #400 reset=~reset;

initial #1000 $finish;

endmodule
