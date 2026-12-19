`timescale 1ns/1ps
module regfile(input clk, rst, reg_write,
    input [4:0] rs1_addr, rs2_addr, rd_addr, input [31:0] rd_data,
    output [31:0] rs1_data, rs2_data);
    reg [31:0] regs [0:31];
    integer i;
    always @(posedge clk) begin
        if (rst) begin
            for (i=0; i<32; i=i+1) regs[i] <= 0;
        end else if (reg_write && rd_addr != 0)
            regs[rd_addr] <= rd_data;
    end
    assign rs1_data = rs1_addr == 0 ? 0 : regs[rs1_addr];
    assign rs2_data = rs2_addr == 0 ? 0 : regs[rs2_addr];
endmodule
