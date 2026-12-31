module ex_stage (
    input wire [4:0] ALUopE,        // ALU operation code
    input wire ALUSrcE,             // ALU source selection
    input wire [31:0] RD1E,         // Source register 1
    input wire [31:0] RD2E,         // Source register 2
    input wire [31:0] Imm_Ext_E,    // Extended immediate value
    input wire [31:0] PCE,          // PC+4 value for branch calculations
	input wire PC_adderE,
    input wire [31:0] ALUResultM,
    input wire [31:0] ResultW,
    input wire [1:0] ForwardAE,
    input wire [1:0] ForwardBE,

    output wire [31:0] ALUResultE,  // ALU result
    output wire [31:0] WriteDataE,  // Data to be written to memory
    output wire [31:0] PC_newE,
    output wire branch_takenE       // Zero flag from ALU
);

// ALUsrc Mux
wire [31:0] SrcAE, SrcBE;
wire [31:0] MuxRD2E;

// Data Hazard Detect로 생성된 Forward 신호 이용
assign SrcAE = (ForwardAE == 2'b00) ? RD1E : (ForwardAE == 2'b01) ? ResultW : ALUResultM;
assign MuxRD2E = (ForwardBE == 2'b00) ? RD2E : (ForwardBE == 2'b01) ? ResultW : ALUResultM;
assign SrcBE = (ALUSrcE) ? Imm_Ext_E : MuxRD2E;

// ALU Operation
ALU alu (
    .A(SrcAE),
    .B(SrcBE),
    .ALUop(ALUopE),
	
    .Result(ALUResultE),
    .branch_takenE(branch_takenE)
);

// Pass RD2E as WriteDataE for memory write operations
assign WriteDataE = MuxRD2E;

// PC_adder ctrl 신호로 PC_new 구분
assign PC_newE = (PC_adderE) ? RD1E : PCE + Imm_Ext_E;



endmodule