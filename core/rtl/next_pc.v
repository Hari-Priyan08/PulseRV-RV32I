`timescale 1ns/1ps
module next_pc(input [31:0] pc,rs1_data,imm, input branch_taken,jump,jalr,
    output [31:0] pc_plus4,pc_next);
    wire [31:0] relative, indirect, candidate;
    adder seq(pc,32'd4,pc_plus4);
    adder rel(pc,imm,relative);
    adder ind(rs1_data,imm,indirect);
    mux2 take_offset(pc_plus4,relative,jump | branch_taken,candidate);
    mux2 take_indirect(candidate,{indirect[31:1],1'b0},jalr,pc_next);
endmodule
