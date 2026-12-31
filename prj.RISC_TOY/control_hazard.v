module control_hazard(
    input CLK,
    input RSTN,
    input [31:0] INSTR,
    output reg STALL
);

// 클럭 2사이클 동안 STALL 신호 유지를 위한 카운터 구현

wire [4:0] opcode;
reg [1:0] stall_counter;        // 클럭 2사이클을 위한 2비트 카운터 

assign opcode = INSTR[31:27];   // opcode로 J, JL, BR, BRL 판단

always @(posedge CLK or negedge RSTN) begin
    if (!RSTN) begin
        STALL <= 1'b0;
        stall_counter <= 2'b00;
    end else begin
        if (stall_counter > 0) begin
            stall_counter <= stall_counter - 1;
            if (stall_counter == 1) begin
                STALL <= 1'b0;               // 2사이클 이후 STALL 신호 비활성화
            end
        end else begin
            case (opcode)
                5'b01111, 5'b10000, 5'b10001, 5'b10010: begin
                    STALL <= 1'b1;
                    stall_counter <= 2'b10;  // 2사이클 STALL 신호 활성화 시작
                end
                default: begin
                    STALL <= 1'b0;
                end
            endcase
        end
    end
end

endmodule