`timescale 1ns / 1ps
module shiftReg(
    input clk, A1, A2, reset,
    output reg [7:0] Q
);

always @(posedge clk or posedge reset)begin
    if (!reset) Q<=8'b00000000;
    else Q<={Q[6:0], (A1 & A2)};
end

endmodule
