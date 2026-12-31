module mem_stage(
    input [31:0] ALUResultM,
    input [31:0] PC_newM,
    input [31:0] WriteDataM,
    input [31:0] DRDATA,
    input MemWriteM,
    input RelativeM,
    output DREQ,
    output DRW,
    output [29:0] DADDR,
    output [31:0] DWDATA,
    output [31:0] Mem_resultM
);

// Relative ctrl 신호에 따라 DATA_MEM에 보낼 PC, ALU결과 선택
wire [31:0] DA;
assign DA = (RelativeM) ? PC_newM : ALUResultM;

// DATA_MEM에서 받은 데이터값 할당
wire [31:0] Mem_resultM;
assign Mem_resultM = DRDATA;  

// DATA_MEM 활성화 신호
assign DREQ = 1'b1;             // DATA_MEM 접근 신호
assign DRW = MemWriteM;			// DATA_MEM 읽기 혹은 쓰기 결정 

assign DADDR = DA[29:0];		// DATA_MEM 접근할 주소 지정
assign DWDATA = WriteDataM;		// DATA_MEM 기록을 위한 데이터

endmodule

