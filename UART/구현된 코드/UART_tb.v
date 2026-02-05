`timescale 1ns / 1ps

module UART_tb();

wire [7:0] RBR;
reg [7:0] TBR;
reg clk, MR, PI, EPE, TBRL, DDR;
wire FE, PE, OE, DR, TBRE;
wire loop;

UART main(
    .clk(clk), .x(loop), .MR(MR), .PI(PI), .EPE(EPE), .TBRL(TBRL), .DDR(DDR),
    .TBR(TBR), .RBR(RBR),
    .FE(FE), .PE(PE), .OE(OE), .DR(DR), .TBRE(TBRE), .TRO(loop)
);

initial begin
    clk = 0; MR = 1; PI = 0; EPE = 0; TBRL = 1; TBR = 8'h00; DDR = 0;
    #20 MR = 0;
    
    TBR = 8'b10100101;
    #10 TBRL = 0;     
    #200 TBRL = 1; //230 ns     
    
    #1670 DDR=1;//1900 ns
    #10 DDR=0;
    
    #3000;
    $finish;
end

always #5 clk=~clk;

endmodule
