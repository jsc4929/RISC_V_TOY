
// You are able to add additional modules and instantiate in RISC_TOY.
// Please note that you should include those modules together in 'prj2.f' to properly compile the file.


////////////////////////////////////
//  TOP MODULE
////////////////////////////////////
module RISC_TOY (
    input     wire              CLK,
    input     wire              RSTN,
    output    wire              IREQ,                    // INST_MEM 접근 신호
    output    wire    [29:0]    IADDR,                   // INST_MEM 읽을 데이터 주소 지정
    input     wire    [31:0]    INSTR,                   // INST_MEM 메모리에서 읽힌 Instruction 데이터
    output    wire              DREQ,                    // DATA_MEM 접근 신호
    output    wire              DRW,                     // DATA_MEM 읽기 혹은 쓰기 결정
    output    wire    [29:0]    DADDR,                   // DATA_MEM 접근할 주소 지정
    output    wire    [31:0]    DWDATA,                  // DATA_MEM 쓰기 위한 데이터
    input     wire    [31:0]    DRDATA                   // DATA_MEM 메모리에서 읽은 데이터
);

    // WRITE YOUR CODE

// Branch, Jump control

wire [31:0] PC_branch;                                  
assign PC_branch = PC_newE;                              // Ex_stage에서 출력되는 PC_branch

wire STALL;                                              // INSTR 명령어 opcode가 BR, J이면 STALL 2사이클 활성화
wire PC_write;
assign PC_write = (branch_takenE & BranchE) | JumpE ;    // Ex_stage에서 출력되는 신호로 PC_write 활성화


// IF piperegs

reg [31:0] PC_branchF;
reg PC_WriteF, STALLF;
always @(*) begin                        // PC_branch, PC_Write, STALL  RSTN시 초기화
    if (!RSTN) begin
        PC_branchF <= 32'b0;
        PC_WriteF <= 1'b0;
        STALLF <= 1'b0;
    end else begin
        PC_branchF <= PC_branch;
        PC_WriteF <= PC_write;
        STALLF <= STALL;
    end
end


// #1 Fetch 단계

wire [31:0] PCF;
wire [31:0] PC_prevF;

if_stage IF (
    .CLK(CLK),
    .RSTN(RSTN),
    .PC_write(PC_WriteF),               // ctrl 신호 j,b가 충족된 branch_takenE가 on이면 + (Branchop or jump op)
    .PC_branch(PC_branchF),             // ALU에서 출력된 새로운 PC
    .STALL(STALLF),
    .IADDR(IADDR),
    .IREQ(IREQ),
    .PCF(PCF),
	.PC_prev(PC_prevF)
);


// IF/ID Register

reg [31:0] PCD;
reg [31:0] INSTR_D;
reg [31:0] PC_prevD;

always @(posedge CLK or negedge RSTN) begin    // INST_MEM에서 받은 명령어 Reg에 연결 
    if (!RSTN) begin
        PCD <= 32'd0;
        INSTR_D <= 32'd0;
		PC_prevD <= 32'd0;
    end else begin
        PCD <= PCF;                    // Fetch 단계 이후 나온 PC값
        INSTR_D <= INSTR;              // Fetch 단계 이후 I_MEM에서 받은 32비트 INSTR
		PC_prevD <= PC_prevF;          // Fetch 단계 이후 나온 CurrentPC값 
    end
end


// #2 Decode 단계

wire [4:0] ALUopD;
wire ALUSrcD, MemWriteD, RegWriteD, PC_adderD, RelativeD, CheckloadD;
wire [1:0] MemtoRegD;
wire BranchD, JumpD; 
wire [31:0] Imm_Ext_D, RD1D, RD2D;
wire [4:0] rbD, raD, rcD;
wire [2:0] condD;

id_stage ID_stage (
    .CLK(CLK),
    .RSTN(RSTN),
    .INSTR(INSTR_D),
    .RegWriteW(RegWriteW),              //ctrl signal : ctrl unit에서 wb까지 전달되어 입력됨
    .Write_regW(Write_regW),            // write address : wb에서 출력됨
    .ResultW(ResultW),                  //Data In : wb에서 출력됨

    .ALUopD(ALUopD),                    // ctrl signal : ALU의 연산결정
    .ALUSrcD(ALUSrcD),                  // ctrl signal : scrBE를 RD2 or Imm_Ext_E 결정
    .BranchD(BranchD),  
    .JumpD(JumpD),
    .PC_adderD(PC_adderD),              // ctrl signal : PC_adder의 결과(PCTarget) 결정
    .RelativeD(RelativeD),              // ctrl siganl : DADDER 입력값 선택
    .MemWriteD(MemWriteD),              // ctrl signal : data_mem read/write : 0read, 1write
    .RegWriteD(RegWriteD),              // ctrl signal : REGFILE WEN
    .CheckloadD(CheckloadD),            // ctrl signal : load 명령어일때 활성화
    .MemtoRegD(MemtoRegD),              // ctrl signal : wb_stage에서 연산결과 or read_data_mem 결정
    .Imm_Ext_D(Imm_Ext_D),              // ctrl signal : sign_extend를 선택
    .RD1(RD1D),
    .RD2(RD2D),
    .rb_D(rbD),                         // Data Hazard 처리를 위한 출력
    .ra_D(raD),
    .rc_D(rcD)
);

// Jump 명령어 활성화에 따라 PC_src값 할당
wire [31:0] PC_src;
assign PC_src = (JumpD) ? PCD : PC_prevD;

// ID/EX Register

// EX 스테이지 파이프라인 레지스터 선언
reg [31:0] PCE;                         // EX 스테이지의 PC
reg [31:0] RD1E, RD2E, Imm_Ext_E;       // EX 스테이지의 레지스터 데이터
reg [4:0] ALUopE;
reg ALUSrcE, BranchE, JumpE, MemWriteE, RegWriteE, PC_adderE, RelativeE, CheckloadE;
reg [1:0] MemtoRegE;
reg [4:0] rbE, raE, rcE;

always @(posedge CLK or negedge RSTN) begin
    if (!RSTN) begin
    // 레지스터 초기화
        PCE <= 32'b0;
        ALUopE <= 5'b0;
        ALUSrcE <= 1'b0;
        RD1E <= 32'b0;
        RD2E <= 32'b0;
        Imm_Ext_E <= 32'b0;
        raE <= 5'b0;
        rbE <= 5'b0;
        rcE <= 5'b0;
    // 레지스터에 보내줄 control signal
        BranchE <= 1'b0;
        JumpE <= 1'b0;
        CheckloadE <= 1'b0;
        MemWriteE <= 1'b0;
        RegWriteE <= 1'b0;
        MemtoRegE <= 2'b00;
        PC_adderE <= 1'b0;
        RelativeE <= 1'b0;
    end else begin
    // 레지스터 업데이트
        PCE <= PC_src;
        ALUopE <= ALUopD;
        ALUSrcE <= ALUSrcD;
        RD1E <= RD1D;
        RD2E <= RD2D;
        Imm_Ext_E <= Imm_Ext_D;
        rbE <= rbD;
        raE <= raD;
        rcE <= rcD;
    // 레지스터에 보내줄 control signal
        BranchE <= BranchD;
        JumpE <= JumpD;
        MemWriteE <= MemWriteD;
        RegWriteE <= RegWriteD;
        CheckloadE <= CheckloadD;
        MemtoRegE <= MemtoRegD;
        PC_adderE <= PC_adderD;
        RelativeE <= RelativeD;
    end
end


// #3 Execute 단계

wire [31:0] ALUResultE, WriteDataE, PC_newE;
wire branch_takenE;

ex_stage EX_stage (
    .ALUopE(ALUopE),
    .ALUSrcE(ALUSrcE),
    .PC_adderE(PC_adderE),
    .RD1E(RD1E),
    .RD2E(RD2E),
    .Imm_Ext_E(Imm_Ext_E),
    .PCE(PCE),
    .ALUResultM(ALUResultM),
    .ResultW(ResultW),
    .ForwardAE(ForwardAE),
    .ForwardBE(ForwardBE),

    .ALUResultE(ALUResultE),
    .WriteDataE(WriteDataE),
    .PC_newE(PC_newE),
    .branch_takenE(branch_takenE)
);

// EX/MEM Register

// EX/MEM 파이프라인 레지스터
reg [31:0] PCM, PC_newM;                 //PC_New: Relative op 때문에 전달
reg [31:0] ALUResultM, WriteDataM;
reg [4:0] Write_regM;                    // raM과 같은 데이터, Hazard 처리와 구분을 위해 분리
reg MemWriteM, RegWriteM, RelativeM, CheckloadM;
reg [1:0] MemtoRegM;
reg [4:0] raM;

always @(posedge CLK or negedge RSTN) begin
    if (!RSTN) begin
    // 레지스터 초기화
        PCM <= 32'b0;
        ALUResultM <= 32'b0;
        WriteDataM <= 32'b0;
        Write_regM <= 5'b0;
        PC_newM <= 32'b0;
        raM <= 5'b0;
    // 레지스터에 보내줄 control signal
        MemWriteM <= 1'b0;
        RegWriteM <= 1'b0;
        CheckloadM <= 1'b0;
        MemtoRegM <= 2'b00;
        RelativeM <= 1'b0;
        
    end else begin
    // 레지스터 업데이트
        PCM <= PCE;
        ALUResultM <= ALUResultE;
        WriteDataM <= WriteDataE;
        Write_regM <= raE;
        PC_newM <= PC_newE;
    // 레지스터에 보내줄 control signal
        MemWriteM <= MemWriteE;
        RegWriteM <= RegWriteE;
        CheckloadM <= CheckloadE;
        MemtoRegM <= MemtoRegE;
        RelativeM <= RelativeE;
        raM <= raE;
    end
end


// #4 memory 단계

wire [31:0] Mem_resultW;

mem_stage Mem_stage(
    .ALUResultM(ALUResultM),
    .PC_newM(PC_newM),
    .WriteDataM(WriteDataM),
    .MemWriteM(MemWriteM),
    .RelativeM(RelativeM),
    .DRDATA(DRDATA),
    .DREQ(DREQ),
    .DRW(DRW),
    .DADDR(DADDR),
    .DWDATA(DWDATA),
    .Mem_resultM(Mem_resultW)
);

// MEM/WB register

reg [31:0] ALUResultW, PCW;
reg [4:0] Write_regW;
reg [4:0] raW;
reg RegWriteW, CheckloadW;
reg [1:0] MemtoRegW;

always @ (posedge CLK, negedge RSTN) begin
   if(~RSTN) begin
    //data
        ALUResultW <= 32'b0;
        PCW <= 32'b0;
        Write_regW <= 5'b0;
        raW <= 5'b0;
    //ctrl signal
        MemtoRegW <= 2'b0;
        CheckloadW <= 1'b0;
        RegWriteW <= 1'b0;
      
   end else begin
    //data
        ALUResultW <= ALUResultM;
        PCW <= PCM;
        Write_regW <= Write_regM;
        raW <= raM;
    //ctrl signal
        MemtoRegW <= MemtoRegM;
        CheckloadW <= CheckloadM;
        RegWriteW <= RegWriteM;      
   end
end


// #5 wb_stage

wire [31:0] ResultW;

wb_stage Wb_stage(
    .MemtoRegW(MemtoRegW),
    .PCW(PCW),
    .Mem_resultW(Mem_resultW),
    .ALUResultW(ALUResultW),
    .ResultW(ResultW)
);

// ## Data Hazard 처리

wire [1:0] ForwardAE, ForwardBE;

data_hazard Data_hazard(
    .rbE(rbE),
    .rcE(rcE),
    .raM(raM),
    .raW(raW),
    .RegWriteM(RegWriteM),
    .RegWriteW(RegWriteW),
    .CheckloadM(CheckloadM),
    .CheckloadW(CheckloadW),
    .ForwardAE(ForwardAE),
    .ForwardBE(ForwardBE)
);

// ## Control Hazard 처리

control_hazard Control_hazard(
    .CLK(CLK),
    .RSTN(RSTN),
    .INSTR(INSTR),
    .STALL(STALL)
);

endmodule
