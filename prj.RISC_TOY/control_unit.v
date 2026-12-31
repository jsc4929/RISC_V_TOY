module control_unit (
    input [4:0] Opcode,   				 // 5비트 INSTR MSB값
    input [4:0] Rb,       				 // ST, LD에서 동작을 나누기위한 Rb field (11111)
    input i, 			  				 // shift연산 case를 나누기 위함
	input [2:0] cond,
// 바로 사용
    output [1:0] ImmSrcD,                // Imm값 선택 신호, 17비트(0) or 22비트(1)
	output RegDstD,                      // Write_register MUX 컨트롤 , Rformat이면 Rd 활성화
// ID/EX까지만
    output [4:0] ALUopD,                 // ALU control에 보낼 4비트 opcode
    output ALUSrcD,                      // 명령어에 const/address 더하기 수행
	output PC_adderD,					 // PC를 사용하거나 PC를 연산하는 유닛 설정 (BR, J , LDR, STR)
// EX/MEM까지만
    output BranchD,                      // Branch
    output JumpD,                        // Jump
    output MemWriteD,                    // sw 명령어일때만 1
	output RelativeD,					 // STR,LDR에서 DADDR 결정 0: ALU_result, 1: PCtarget
// MEM/WB까지만
    output RegWriteD,                    // Register 활성화 신호 , Rformat이면 Rd 활성화
    output [1:0] MemtoRegD,              // 메모리 출력 결과 Read_data 보낼지 컨트롤
	output CheckloadD                    // load 활성화
);

// Internal signals
reg [1:0] imm_src;
reg [4:0] alu_op;
reg alu_src;
reg branch, jump;
reg mem_write;
reg reg_write, regdst;
reg [1:0] mem_to_reg;                    //00:alu_result 01: mem_result 10: PC_result
reg PC_adder;
reg Relative;
reg checkload;

// Combinational logic using always block
always @(*) begin
    // Default values
    alu_op = 5'b0;
    reg_write = 1'b0;
    regdst = 1'b0;
    mem_write = 1'b0;
    mem_to_reg = 2'b00;
    jump = 1'b0;
    branch = 1'b0;
    alu_src = 1'b0;
    imm_src = 2'b00;
	PC_adder = 1'b0;
	Relative = 1'b0;
	checkload = 1'b0;
	
    case (Opcode)
            5'b00000: begin // ADDI
            alu_op = 5'd0; 			 // +
            alu_src = 1'b1;          // Immediate 값 사용
            reg_write = 1'b1;        // 레지스터 쓰기 활성화
            imm_src = 2'b00;         // 17비트 sign Immediate
			mem_to_reg = 2'b00;		 // alu result
			checkload = 1'b0;
			branch = 1'b0;
        end
		
			5'b00001: begin // ANDI
            alu_op = 5'd1;			 // & 
			alu_src = 1'b1;          // Immediate 값 사용
            reg_write = 1'b1;        // 레지스터 쓰기 활성화
            imm_src = 2'b00;         // 17비트 sign Immediate
			mem_to_reg = 2'b00;		 // alu result
			checkload = 1'b0;
			branch = 1'b0;
        end

			5'b00010: begin // ORI
            alu_op = 5'd2; 			 // |
            alu_src = 1'b1;          // Immediate 값 사용
            reg_write = 1'b1;        // 레지스터 쓰기 활성화
            imm_src = 2'b00;         // 17비트 sign Immediate
			mem_to_reg = 2'b00;		 // alu result
			checkload = 1'b0;
			branch = 1'b0;
        end

			5'b00011: begin // MOVI
			alu_op = 5'd3;			 // = B
			alu_src = 1'b1;          // Immediate 값 사용
            reg_write = 1'b1;        // 레지스터 쓰기 활성화
            imm_src = 2'b00;         // 17비트 sign Immediate
			mem_to_reg = 2'b00;		 // alu result
			checkload = 1'b0;
			branch = 1'b0;
		end
			5'b00100: begin // ADD
			alu_op = 5'd0;			 // +
			regdst = 1'b0;			 // ra 대신 rc 사용
			alu_src = 1'b0;          // R[rc] 값 사용
            reg_write = 1'b1;        // 레지스터 쓰기 활성화
			mem_to_reg = 2'b00;		 // alu result
			checkload = 1'b0;
			branch = 1'b0;
		end
			5'b00101: begin // SUB
			alu_op = 5'd4;			 // -
			regdst = 1'b0;			 // ra 대신 rc 사용
			alu_src = 1'b0;          // R[rc] 값 사용
            reg_write = 1'b1;        // 레지스터 쓰기 활성화
			mem_to_reg = 2'b00;		 // alu result
			checkload = 1'b0;
			branch = 1'b0;
		end	
			5'b00110: begin // NEG
			alu_op = 5'd5;			 // = -B
			regdst = 1'b0;			 // ra 대신 rc 사용
			alu_src = 1'b0;          // R[rc] 값 사용
            reg_write = 1'b1;        // 레지스터 쓰기 활성화
			mem_to_reg = 2'b00;		 // alu result
			checkload = 1'b0;
			branch = 1'b0;
		end
			5'b00111: begin // NOT
			alu_op = 5'd6;			 // = ~B
			regdst = 1'b0;			 // ra 대신 rc 사용
			alu_src = 1'b0;          // R[rc] 값 사용
            reg_write = 1'b1;        // 레지스터 쓰기 활성화
			mem_to_reg = 2'b00;		 // alu result
			checkload = 1'b0;
			branch = 1'b0;
		end	
			5'b01000: begin // AND
			alu_op = 5'd1;			 // &
			regdst = 1'b0;			 // ra 대신 rc 사용
			alu_src = 1'b0;          // R[rc] 값 사용
            reg_write = 1'b1;        // 레지스터 쓰기 활성화
			mem_to_reg = 2'b00;		 // alu result
			checkload = 1'b0;
			branch = 1'b0;
		end	
			5'b01001: begin // or
			alu_op = 5'd2;			 // |
			regdst = 1'b0;			 //ra 대신 rc 사용
			alu_src = 1'b0;          // R[rc] 값 사용
            reg_write = 1'b1;        // 레지스터 쓰기 활성화
			mem_to_reg = 2'b00;		 //alu result
			checkload = 1'b0;
			branch = 1'b0;
		end	
			5'b01010: begin // XOR
			alu_op = 5'd7;			 // ^
			regdst = 1'b0;			 //ra 대신 rc 사용
			alu_src = 1'b0;          // R[rc] 값 사용
            reg_write = 1'b1;        // 레지스터 쓰기 활성화
			mem_to_reg = 2'b00;		 //alu result
			checkload = 1'b0;
			branch = 1'b0;
		end	
			5'b01011: begin // LSR
			alu_op = 5'd8;			 // >>
            reg_write = 1'b1;        // 레지스터 쓰기 활성화
			mem_to_reg = 2'b00;		 // alu result
			regdst = 1'b0;			 // ra 대신 rc 사용
			if(i) alu_src = 1'b0;	 // R[rc] 값 사용
			else alu_src = 1'b1;	 // imm값 사용 , 하위 5bit만 쓰기에 ext는 X
			branch = 1'b0;
		end
			
			5'b01100: begin // ASR
			alu_op = 5'd9;			 // >>>
            reg_write = 1'b1;        // 레지스터 쓰기 활성화
			mem_to_reg = 2'b00;		 // alu result
			regdst = 1'b0;			 // ra 대신 rc 사용
			if(i) alu_src = 1'b0;	 // R[rc] 값 사용
			else alu_src = 1'b1;	 // imm값 사용 , 하위 5bit만 쓰기에 ext는 X
			branch = 1'b0;
		end
			
			5'b01101: begin // SHL
			alu_op = 5'd10;			 // <<
            reg_write = 1'b1;        // 레지스터 쓰기 활성화
			mem_to_reg = 2'b00;		 // alu result
			regdst = 1'b0;			 // ra 대신 rc 사용
			if(i) alu_src = 1'b0;	 // R[rc] 값 사용
			else alu_src = 1'b1;	 // imm값 사용 , 하위 5bit만 쓰기에 ext는 X
			branch = 1'b0;
		end
			
			5'b01110: begin // ROR
			alu_op = 5'd11;			 // Rotation
            reg_write = 1'b1;        // 레지스터 쓰기 활성화
			mem_to_reg = 2'b00;		 // alu result
			regdst = 1'b0;			 // ra 대신 rc 사용
			checkload = 1'b0;
			if(i) alu_src = 1'b0;	 // R[rc] 값 사용
			else alu_src = 1'b1;	 // imm값 사용 , 하위 5bit만 쓰기에 ext는 X
			branch = 1'b0;

		end
			
			5'b01111: begin // BR
			branch = 1'b1;
			PC_adder = 1'b1;		 // PCtarget = R[rb]
			regdst = 1'b0;			 // ra 대신 rc 사용
			alu_src = 1'b0;			 // R[rc]값 사용
			checkload = 1'b0;
			if(cond == 3'd0) ;		 // nothing
			else if (cond == 3'd1) alu_op = 5'd12; //always
			else if (cond == 3'd2) alu_op = 5'd13; //zero
			else if (cond == 3'd3) alu_op = 5'd14; //non_zero
			else if (cond == 3'd4) alu_op = 5'd15; //plus
			else if (cond == 3'd5) alu_op = 5'd16; //minus
		end
			
			5'b10000: begin // BRL
			branch = 1'b1;
			PC_adder = 1'b1;		// PCtarget = R[rb]
			mem_to_reg = 2'b10;		// R[ra] = PC_result
			reg_write = 1'b1;		// reg write active
			regdst = 1'b0;			// ra 대신 rc 사용
			alu_src = 1'b0;			// R[rc]값 사용
			checkload = 1'b0;
			if(cond == 3'd0) ;		// nothing
			else if (cond == 3'd1) alu_op = 5'd12; //always
			else if (cond == 3'd2) alu_op = 5'd13; //zero
			else if (cond == 3'd3) alu_op = 5'd14; //non_zero
			else if (cond == 3'd4) alu_op = 5'd15; //plus
			else if (cond == 3'd5) alu_op = 5'd16; //minus
		end
			
			5'b10001: begin //J
			jump = 1'b1;			
			PC_adder = 1'b0;		     // PCtarget = PC + imm22;
			imm_src = 2'b01;             // 22비트 sign Immediate
			checkload = 1'b0;
			branch = 1'b0;
		end
			
			5'b10010: begin //JL
			jump = 1'b1;			
			PC_adder = 1'b0;			 // PCtarget = PC + imm22;
			mem_to_reg = 2'b10;			 // R[ra] = PC_result (link)
			imm_src = 2'b01;         	 // 22비트 sign Immediate
			reg_write = 1'b1;			 // reg write active
			checkload = 1'b0;
			branch = 1'b0;
		end
			
			5'b10011: begin //LD
			if(Rb == 5'b11111) begin
				alu_op = 5'd3;			 // movi
				imm_src = 2'b10;		 // zeroExt
				alu_src = 1'b1;    		 // Immediate 값 사용
				reg_write = 1'b1;        // 레지스터 쓰기 활성화
				mem_to_reg = 2'b01;		 // Read_data_result
				mem_write = 1'b0;		 // data_mem read
				checkload = 1'b1;
				branch = 1'b0;
			end
			else begin
				alu_op = 5'd0;			 // add
				imm_src = 2'b00;		 //	signExt imm17
				alu_src = 1'b1;     	 // Immediate 값 사용
				reg_write = 1'b1;        // 레지스터 쓰기 활성화
				mem_to_reg = 2'b01;		 // Read_data_result
				mem_write = 1'b0;		 // data_mem read
				checkload = 1'b1;
				branch = 1'b0;
			end 
		end
			
			5'b10100: begin //LDR
				imm_src = 2'b01;		 //	sign Ext imm22
				PC_adder = 1'b0;		 // PCtarget = PC + imm22;
				reg_write = 1'b1;        // 레지스터 쓰기 활성화
				Relative = 1'b1;		 // DADDR를 PCtarget으로 설정
				mem_to_reg = 2'b01;		 // Read_data_result
				mem_write = 1'b0;		 // data_mem read
				checkload = 1'b1;
				branch = 1'b0;
		end
			
			5'b10101: begin //ST
			if(Rb == 5'b11111) begin
				alu_op = 5'd3;			 //movi
				imm_src = 2'b10;		 //zeroExt
				alu_src = 1'b1;     	 // Immediate 값 사용
				mem_write = 1'b1;		 // data_mem write
				regdst = 1'b1; 			 // rc 대신 ra 사용
				checkload = 1'b0;
				branch = 1'b0;
			end
			else begin
				alu_op = 5'd0;			 // add
				imm_src = 2'b00;		 //	sign Ext imm17
				alu_src = 1'b1;     	 // Immediate 값 사용
				mem_write = 1'b1;		 // data_mem write
				regdst = 1'b1; 			 // rc 대신 ra 사용
				checkload = 1'b0;
				branch = 1'b0;
			end
		end
			
			5'b10110: begin //STR
				imm_src = 2'b01;		 //	sign Ext imm22
				Relative = 1'b1;		 // DADDR를 PCtarget으로 설정
				alu_src = 1'b1;     	 // Immediate 값 사용
				PC_adder = 1'b0;		 // PCtarget = PC + imm22;
				mem_write = 1'b1;		 // data_mem write
				regdst = 1'b1; 			 // rc 대신 ra 사용
				checkload = 1'b0;
				branch = 1'b0;
			end
			default: begin
				branch = 1'b0;
				reg_write = 1'b0;
			end
    endcase
end

// Assign output signals
assign ALUopD = alu_op;
assign RegWriteD = reg_write;
assign RegDstD = regdst;
assign MemWriteD = mem_write;
assign MemtoRegD = mem_to_reg;
assign JumpD = jump;
assign BranchD = branch;
assign ALUSrcD = alu_src;
assign ImmSrcD = imm_src;

assign PC_adderD = PC_adder;
assign RelativeD = Relative;
assign CheckloadD = checkload;
endmodule

