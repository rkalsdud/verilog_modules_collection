`timescale 1ns / 1ps
module receiver(
    input clk, x, MR, PI, EPE, DDR,
    output reg [7:0] RBR,
    output reg FE, PE, OE, DR
);

reg [2:0] state, idx;
reg [3:0] cnt;
localparam IDLE=3'b000, START=3'b001, DATA=3'b010, PARITY=3'b011, STOP=3'b100;

task startLogic;
inout [3:0] cnt;
input x;
inout [2:0] state;

begin
    if (cnt==4'b0111) begin
        if (x==1'b0) begin
            state=DATA;
            cnt=4'b0000;
        end
        else state=IDLE;
    end
    else cnt=cnt+1;
end
endtask

task receiverRegister;
inout [3:0] cnt;
input x;
inout [2:0] state, idx;
inout [7:0] RBR;
input PI;

begin
    if (cnt==4'b1111) begin
        RBR[idx]=x;
        if (idx==3'b111) begin
            if (PI) state=STOP;
            else state=PARITY;
            cnt=4'b0000; 
        end
        idx=idx+1;
    end
    cnt=cnt+1;
end
endtask

task parityLogic;
inout [3:0] cnt;
input x;
inout [2:0] state;
input [7:0] RBR;
input PI, EPE;
inout PE;

integer i, temp;

begin
    if (cnt==4'b1111)begin
        temp=1'b0;
        if (!PI) begin
            for (i=0;i<8;i=i+1) temp=RBR[i]^temp;
            temp=x^temp;
            if (!EPE) temp=~temp;//odd parity
        end
        state=STOP;
        cnt=4'b0000;
        PE=temp;
    end
    else cnt=cnt+1;
end
endtask

task stopLogic;
inout [3:0] cnt;
input x;
inout [2:0] state;
inout FE, DR, OE;

begin
    if (cnt==4'b1111) begin
        if (!x) FE=1'b1;
        else if (DR) OE=1'b1;
        DR=1'b1; 
        state=IDLE;
        cnt=4'b0000;
    end
    cnt=cnt+1;
end    
endtask

//입력 데이터의 순서에 따라 다른 동작을 수행하기 위해, FSM을 활용
always @(posedge clk or posedge MR)begin
    if (MR) {state, FE, PE, OE, cnt, idx, DR} <=0;
    else begin
        if (DDR) DR<=1'b0; 
        
    case (state)
        IDLE:begin
            if (x==1'b0) state<=START;
            cnt<=4'b0000;
        end
        START: startLogic(cnt, x, state);
        DATA: receiverRegister(cnt, x, state, idx, RBR, PI);
        PARITY: parityLogic(cnt, x, state, RBR, PI, EPE, PE);
        STOP: stopLogic(cnt, x, state, FE, DR ,OE);
    endcase end
end

endmodule
