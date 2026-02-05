`timescale 1ns / 1ps

module transmitter(
    input clk, MR, PI, EPE, TBRL,
    input [7:0] TBR,
    output reg TRO, TBRE
);

localparam IDLE=3'b000, START=3'b001, DATA=3'b010, PARITY=3'b011, STOP=3'b100;
reg [2:0] idx, state;
reg [3:0] cnt;

task start;
inout TRO;
inout [2:0] state;
inout TBRE;

begin
    state=DATA;
    TRO=1'b0;
    TBRE=1'b0;
end
endtask

task transmitterRegister;
inout [2:0] idx;
inout TRO;
inout [2:0] state;
input [7:0] TBR;
inout TBRE;
input PI;

begin
    if (idx==3'b000) TBRE=1'b1;
    if (idx==3'b111) begin
        if (PI) state=STOP;
        else state=PARITY;
    end
    TRO=TBR[idx];
    idx=idx+1;
end    
endtask

task parityLogic;
inout TRO;
inout [2:0] state;
input [7:0] TBR;
input PI, EPE;
integer i, temp;

begin
    if (PI) state=STOP;
    else begin
        temp=1'b0; 
        for (i=0;i<8;i=i+1) temp=temp^TBR[i];
        if (!EPE) temp=~temp; //odd parity
        TRO=temp; 
    end 
    state=STOP;
end
endtask

task stop;
inout TRO;
inout [2:0] state;

begin
    state=IDLE;
    TRO=1'b1;
end
endtask

always @(posedge clk or posedge MR)begin
    if (MR) {state, idx, cnt, TBRE, TRO} <=1; 
    else if (cnt==4'b0000) begin case (state)
        IDLE:begin
            if (!TBRL) begin
                state<=START;
                cnt=4'b1111;
            end
        end
        START: start(TRO, state, TBRE);
        DATA: transmitterRegister(idx, TRO, state, TBR, TBRE, PI);
        PARITY: parityLogic(TRO, state, TBR, PI, EPE);
        STOP: stop(TRO, state);
    endcase 
        cnt<=cnt+1; 
    end
    else cnt<=cnt+1;
end

endmodule
