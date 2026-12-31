module wb_stage(
    input [1:0] MemtoRegW,
    input [31:0] PCW,
    input [31:0] Mem_resultW,
    input [31:0] ALUResultW,
    output [31:0] ResultW

);
//REGFile에 입력할 data 결정

assign ResultW = (MemtoRegW[1]) ? PCW : (MemtoRegW[0]) ? Mem_resultW : ALUResultW;	

endmodule