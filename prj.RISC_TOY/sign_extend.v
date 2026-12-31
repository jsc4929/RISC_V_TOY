module sign_extend (
    input wire [21:0] imm22,
    input wire [1:0] sel,
    output reg [31:0] ext_out
);

//sel 00: sign imm17 / 01 : sign imm22 / 10 : zero imm17

    always @(*) begin
        case (sel)
            2'b00: ext_out = {{15{imm22[16]}}, imm22[16:0]};    // sign-extend imm17
            2'b01: ext_out = {{10{imm22[21]}}, imm22};          // sign-extend imm22
            2'b10: ext_out = {15'b0, imm22[16:0]};              // zero-extend imm17
            default: ext_out = 32'b0;                           // default case
        endcase
    end
endmodule