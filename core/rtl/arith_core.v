`timescale 1ns/1ps
module arith_core(input clk,rst);
    wire [31:0] pc,instr,rd_data;
    wire mem_write,mem_read,decode_write;

    wire [6:0] opcode = instr[6:0];
    wire [6:0] funct7 = instr[31:25];
    wire [2:0] funct3 = instr[14:12];
    wire [4:0] rd = instr[11:7];
    wire [4:0] rs1 = instr[19:15];
    wire [4:0] rs2 = instr[24:20];
    wire [31:0] pc_next,rs1_data,rs2_data,imm,alu_b;
    wire [2:0] imm_src;
    wire [1:0] alu_op,result_src;
    wire [3:0] alu_ctrl;
    wire reg_write,alu_src_a,alu_src_b,branch,jump,jalr;
    pc_reg u_pc(clk,rst,pc_next,pc);
    control_unit u_control(opcode,decode_write,imm_src,alu_src_a,alu_src_b,
        mem_write,mem_read,result_src,branch,jump,jalr,alu_op);
    alu_decoder u_decode(alu_op,funct3,funct7[5],opcode[5],alu_ctrl);
    regfile u_regfile(clk,rst,reg_write,rs1,rs2,rd,rd_data,rs1_data,rs2_data);
    imm_gen u_imm(instr,imm_src,imm);
    mux2 u_b(rs2_data,imm,alu_src_b,alu_b);

    assign reg_write = decode_write && (opcode == 7'h33 || opcode == 7'h13);
    adder step(pc,32'd4,pc_next);
    imem #(.INIT_FILE("arith.hex")) u_imem(pc,instr);
    alu u_alu(rs1_data,alu_b,alu_ctrl,rd_data);
endmodule
