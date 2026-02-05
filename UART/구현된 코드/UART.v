`timescale 1ns / 1ps

module UART(
    input clk, MR, PI, EPE, TBRL, x, DDR,
    input [7:0] TBR,
    output [7:0] RBR,
    output FE, PE, OE, DR, TBRE, TRO
);

receiver R(
    .clk(clk), .x(x), .MR(MR), .PI(PI), .EPE(EPE), .DDR(DDR),
    .RBR(RBR),
    .FE(FE), .PE(PE), .OE(OE), .DR(DR)
);

transmitter T(
    .clk(clk), .MR(MR), .TBRL(TBRL), .PI(PI), .EPE(EPE),
    .TBR(TBR),
    .TRO(TRO), .TBRE(TBRE)
);

endmodule