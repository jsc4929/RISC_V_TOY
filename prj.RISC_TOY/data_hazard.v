module data_hazard(
    input [4:0] rbE,
    input [4:0] rcE, 
    input [4:0] raM,
    input [4:0] raW,
    input RegWriteM,
    input RegWriteW,
    input CheckloadM,
    input CheckloadW,

    output [1:0] ForwardAE,
    output [1:0] ForwardBE
);

// 명령어가 load신호가 아니면서 RegWrite를 하는지 판단

assign ForwardAE = ((RegWriteM == 1'b1) & (raM != 5'b0) & (raM == rbE) & (CheckloadM == 1'b0)) ? 2'b10 :         // 1atype Hazard (10)
                   ((RegWriteW == 1'b1) & (raW != 5'b0) & (raW == rbE) & (CheckloadW == 1'b0)) ? 2'b01 : 2'b00;  // 2atype Hazard (01)

assign ForwardBE = ((RegWriteM == 1'b1) & (raM != 5'b0) & (raM == rcE) & (CheckloadM == 1'b0)) ? 2'b10 :         // 1btype Hazard (10)
                   ((RegWriteW == 1'b1) & (raW != 5'b0) & (raW == rcE) & (CheckloadW == 1'b0)) ? 2'b01 : 2'b00;  // 2btype Hazard (01)

endmodule
