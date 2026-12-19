`timescale 1ns/1ps
module branch_unit(input branch, input [2:0] funct3, input [31:0] rs1_data,rs2_data,
    output reg branch_taken);
    wire lt = $signed(rs1_data) < $signed(rs2_data);
    wire ltu = rs1_data < rs2_data;
    always @* begin
        branch_taken = 0;
        if (branch) case (funct3)
            0: branch_taken = rs1_data == rs2_data;
            1: branch_taken = rs1_data != rs2_data;
            4: branch_taken = lt;
            5: branch_taken = !lt;
            6: branch_taken = ltu;
            7: branch_taken = !ltu;
            default: branch_taken = 0;
        endcase
    end
endmodule
