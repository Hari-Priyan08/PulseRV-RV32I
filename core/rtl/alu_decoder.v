`timescale 1ns/1ps
`include "rv32i_defines.vh"
module alu_decoder(input [1:0] alu_op, input [2:0] funct3,
    input funct7_5, opcode_5, output reg [3:0] alu_ctrl);
    always @* begin
        alu_ctrl = `ALU_ADD;
        case (alu_op)
            `ALUOP_PASSB: alu_ctrl = `ALU_PASS_B;
            `ALUOP_FUNCT: case (funct3)
                0: alu_ctrl = opcode_5 && funct7_5 ? `ALU_SUB : `ALU_ADD;
                1: alu_ctrl = `ALU_SLL;
                2: alu_ctrl = `ALU_SLT;
                3: alu_ctrl = `ALU_SLTU;
                4: alu_ctrl = `ALU_XOR;
                5: alu_ctrl = funct7_5 ? `ALU_SRA : `ALU_SRL;
                6: alu_ctrl = `ALU_OR;
                7: alu_ctrl = `ALU_AND;
            endcase
            default: alu_ctrl = `ALU_ADD;
        endcase
    end
endmodule
