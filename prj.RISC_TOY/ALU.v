module ALU (
    input wire [31:0] A,                // 첫 번째 입력 값
    input wire [31:0] B,                // 두 번째 입력 값 또는 즉시 값
    input wire [4:0] ALUop,             // ALU operation code
    output reg [31:0] Result,           // 연산 결과
    output reg branch_takenE            // 분기 플래그
);

wire [4:0] shamt;
assign shamt = B[4:0];

always @(*) begin
    branch_takenE = 0;                              // 분기 플래그 기본값 설정
 
    case (ALUop)
        5'd0: Result = A + B;                       // ADDI(0), ADD(4)
        5'd1: Result = A & B;                       // ANDI(1), AND(8)
        5'd2: Result = A | B;                       // ORI(2),  OR(9)
        5'd3: Result = B;                           // MOVI(3)
        5'd4: Result = A - B;                       // SUB(5)
        5'd5: Result = -B;                          // NEG(6)
        5'd6: Result = ~B;                          // NOT(7)
        5'd7: Result = A ^ B;                       // XOR(10)
        5'd8: Result = (A >> shamt) ;               // LSR(11)           
        5'd9: Result = (A >> shamt) | ({32{A[31]}} << (32 - shamt));    // ASR(12)           
        5'd10: Result = (A << shamt);               // SHL(13)
        5'd11: Result = ((A >> shamt) | (A << (32 - shamt)));           // ROR(14)
		5'd12: branch_takenE = 1'b1;					//BR, BRL 'always'
        5'd13: if(B == 32'd0) branch_takenE = 1'b1;		//BR, BRL 'zero'
		5'd14: if(B != 32'd0) branch_takenE = 1'b1;		//BR, BRL 'non-zero'
		5'd15: if(B[31] == 1'd0) branch_takenE = 1'b1;	//BR, BRL 'plus'
		5'd16: if(B[31] == 1'd1) branch_takenE = 1'b1;	//RB, BRL 'minus'
    endcase
end

endmodule