`ifndef RV32I_DEFINES_VH
`define RV32I_DEFINES_VH
// ALU operations
`define ALU_ADD    4'd0
`define ALU_SUB    4'd1
`define ALU_AND    4'd2
`define ALU_OR     4'd3
`define ALU_XOR    4'd4
`define ALU_SLL    4'd5
`define ALU_SRL    4'd6
`define ALU_SRA    4'd7
`define ALU_SLT    4'd8
`define ALU_SLTU   4'd9
`define ALU_PASS_B 4'd10
// Immediate formats
`define IMM_I 3'd0
`define IMM_S 3'd1
`define IMM_B 3'd2
`define IMM_U 3'd3
`define IMM_J 3'd4
`define ALUOP_ADD   2'd0
`define ALUOP_FUNCT 2'd1
`define ALUOP_PASSB 2'd2
`define RES_ALU 2'd0
`define RES_MEM 2'd1
`define RES_PC4 2'd2
`endif
