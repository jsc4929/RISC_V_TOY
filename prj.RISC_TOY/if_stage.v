module if_stage (
    input wire        CLK,
    input wire        RSTN,
    input wire        PC_write,           // PC_branch ctrl signal
    input wire [31:0] PC_branch,          // Branch target 주소
    input wire        STALL,              // Control_hazard 멈춤 신호
    output [29:0]     IADDR,              // INST_MEM 읽을 데이터 주소 지정
    output            IREQ,               // INST_MEM 접근 신호
    output [31:0]     PCF,                // PC 출력
    output [31:0]	  PC_prev             // current PC 출력

);
// Internal registers
reg [31:0] next_PC;
reg [31:0] PC;

// PC 레지스터
always @(posedge CLK or negedge RSTN) begin
    if (!RSTN) begin
        PC <= 32'b0;
    end else begin
        PC <= next_PC;
    end
end

// next_PC 할당
always @(*) begin
    if (!RSTN) begin
        next_PC = 32'b0;
    end else if (PC_write) begin          // PC_Write 활성화 시 PC_branch 할당
        next_PC = PC_branch;
    end else if (!STALL) begin            // STALL신호 비활성시에만 PC값 업데이트
        next_PC = PC + 3'b100;
    end else begin
        next_PC = PC;
    end
end

assign IADDR = PC[29:0];                               // INST_MEM에 PC값 전달
assign IREQ = RSTN & ~STALL;
assign PCF = PC;                                       // Current PC
assign PC_prev = (PC > 2'b11) ? PC - 3'b100 : 1'b0;    // PC와 PC값 해당 명령어 순서 일치를 위해 구현

endmodule
