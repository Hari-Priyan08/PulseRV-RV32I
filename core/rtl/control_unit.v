`timescale 1ns/1ps
`include "rv32i_defines.vh"
module control_unit(input [6:0] opcode,
    output reg reg_write, output reg [2:0] imm_src,
    output reg alu_src_a,alu_src_b,mem_write,mem_read,
    output reg [1:0] result_src, output reg branch,jump,jalr,
    output reg [1:0] alu_op);
    always @* begin
        reg_write = 1'b0;
        imm_src = `IMM_I;
        alu_src_a = 1'b0;
        alu_src_b = 1'b0;
        mem_write = 1'b0;
        mem_read = 1'b0;
        result_src = `RES_ALU;
        branch = 1'b0;
        jump = 1'b0;
        jalr = 1'b0;
        alu_op = `ALUOP_ADD;
        case (opcode)
            7'h33: begin // R
                reg_write = 1'b1;
                alu_op = `ALUOP_FUNCT;
            end
            7'h13: begin // I
                reg_write = 1'b1;
                alu_src_b = 1'b1;
                alu_op = `ALUOP_FUNCT;
            end
            7'h03: begin // Load
                reg_write = 1'b1;
                alu_src_b = 1'b1;
                mem_read = 1'b1;
                result_src = `RES_MEM;
            end
            7'h23: begin // Store
                imm_src = `IMM_S;
                alu_src_b = 1'b1;
                mem_write = 1'b1;
            end
            7'h63: begin // Branch
                imm_src = `IMM_B;
                branch = 1'b1;
            end
            7'h6f: begin // JAL
                reg_write = 1'b1;
                imm_src = `IMM_J;
                result_src = `RES_PC4;
                jump = 1'b1;
            end
            7'h67: begin // JALR
                reg_write = 1'b1;
                alu_src_b = 1'b1;
                result_src = `RES_PC4;
                jump = 1'b1;
                jalr = 1'b1;
            end
            7'h37: begin // LUI
                reg_write = 1'b1;
                imm_src = `IMM_U;
                alu_src_b = 1'b1;
                alu_op = `ALUOP_PASSB;
            end
            7'h17: begin // AUIPC
                reg_write = 1'b1;
                imm_src = `IMM_U;
                alu_src_a = 1'b1;
                alu_src_b = 1'b1;
            end
            default: begin end // Includes FENCE and SYSTEM
        endcase
    end
endmodule
