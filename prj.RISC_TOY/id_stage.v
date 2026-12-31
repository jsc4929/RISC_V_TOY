module id_stage (
    input wire CLK,
    input wire RSTN,
    input wire [31:0] INSTR,             // 저장된 INSTR 입력받기
// write 결과 다시 받기
    input wire RegWriteW,                // Regwrite 컨트롤 신호 받기
    input wire [4:0] Write_regW,         // WB에서 reg로 받을 주소
    input wire [31:0] ResultW,           // WB에서 받는 결과
// ID/EX까지만
    output wire [4:0] ALUopD,
    output wire ALUSrcD,                 // 명령어에 const/address 더하기 수행  
	output wire PC_adderD,
// EX/MEM까지만
    output wire BranchD,
    output wire JumpD,
    output wire MemWriteD,
	output wire RelativeD,
// MEM/WB까지만
    output wire RegWriteD,
    output wire [1:0] MemtoRegD,
    output wire CheckloadD,
// extend_unit 출력
    output wire [31:0] Imm_Ext_D,        // sign_entend 완료 데이터
// reg_file 출력
    output wire [31:0] RD1,              // ALU input1에 보낼 데이터값
    output wire [31:0] RD2,              // ALU input2에 보낼 데이터값
    output wire [2:0] cond,              // ALU에 보낼 신호
// hazard unit에 보낼 출력값
    output wire [4:0] rb_D,
    output wire [4:0] ra_D,
    output wire [4:0] rc_D
);

wire [31:0] RD1_wire, RD2_wire;
wire [1:0] ImmSrcD;

// Control Unit Instance
control_unit control (
    .Opcode(INSTR[31:27]),
    .Rb(INSTR[21:17]),
    .i(INSTR[5]),
	.cond(INSTR[2:0]),

    .ALUopD(ALUopD),
    .ImmSrcD(ImmSrcD),
    .ALUSrcD(ALUSrcD),
    .BranchD(BranchD),
    .JumpD(JumpD),
	.PC_adderD(PC_adderD),
	.RelativeD(RelativeD),
    .MemWriteD(MemWriteD),
    .RegWriteD(RegWriteD),
    .CheckloadD(CheckloadD),
    .MemtoRegD(MemtoRegD),
    .RegDstD(RegDstD)                
);

wire [4:0] RA1_src; 
assign RA1_src = (!RegDstD) ? INSTR[16:12] : INSTR[26:22];

// Register File Instance
REGFILE regfile (
    .CLK(CLK),
    .RSTN(RSTN),
    .RA0(INSTR[21:17]),			// rb
    .RA1(RA1_src),				// ra or rc
    .WEN(~RegWriteW),           // Write enable (active low)
    .WA(Write_regW),            // Write address
    .DI(ResultW),               // Data input

    .DOUT0(RD1_wire),           // Data output 0
    .DOUT1(RD2_wire)            // Data output 1
);

// Sign Extender Instance
sign_extend extension (
    .imm22(INSTR[21:0]),
    .sel(ImmSrcD),
    
    .ext_out(Imm_Ext_D)
);

// Assign output signals
assign rb_D = INSTR[21:17];
assign ra_D = INSTR[26:22];
assign rc_D = INSTR[16:12];

assign RD1 = RD1_wire;
assign RD2 = RD2_wire;


endmodule
