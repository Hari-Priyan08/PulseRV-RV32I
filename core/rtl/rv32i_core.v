`timescale 1ns/1ps
module rv32i_core(input clk,rst, output [31:0] pc, input [31:0] instr,
    output mem_write,mem_read, output [31:0] mem_addr,mem_wdata,
    output [3:0] wstrb, input [31:0] mem_rdata);
    wire [31:0] rd_data,alu_a,alu_result,load_data,pc_plus4;
    wire branch_taken;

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
    control_unit u_control(opcode,reg_write,imm_src,alu_src_a,alu_src_b,
        mem_write,mem_read,result_src,branch,jump,jalr,alu_op);
    alu_decoder u_decode(alu_op,funct3,funct7[5],opcode[5],alu_ctrl);
    regfile u_regfile(clk,rst,reg_write,rs1,rs2,rd,rd_data,rs1_data,rs2_data);
    imm_gen u_imm(instr,imm_src,imm);
    mux2 u_b(rs2_data,imm,alu_src_b,alu_b);

    mux2 u_a(rs1_data,pc,alu_src_a,alu_a);
    alu u_alu(alu_a,alu_b,alu_ctrl,alu_result);
    assign mem_addr = alu_result;
    branch_unit u_branch(branch,funct3,rs1_data,rs2_data,branch_taken);
    next_pc u_next(pc,rs1_data,imm,branch_taken,jump,jalr,pc_plus4,pc_next);
    lsu u_lsu(mem_write,funct3,alu_result[1:0],rs2_data,mem_rdata,mem_wdata,wstrb,load_data);
    mux4 u_wb(alu_result,load_data,pc_plus4,32'd0,result_src,rd_data);
endmodule
