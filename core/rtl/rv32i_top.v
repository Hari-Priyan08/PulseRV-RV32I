`timescale 1ns/1ps
module rv32i_top #(parameter INIT_FILE="p1.hex")(input clk,rst);
    wire [31:0] pc,instr,mem_addr,mem_wdata,mem_rdata;
    wire [3:0] wstrb;
    wire mem_write,mem_read;
    rv32i_core u_core(clk,rst,pc,instr,mem_write,mem_read,mem_addr,mem_wdata,wstrb,mem_rdata);
    imem #(.DEPTH(1024),.INIT_FILE(INIT_FILE)) u_imem(pc,instr);
    dmem #(.DEPTH(1024)) u_dmem(clk,mem_write && !rst,wstrb,mem_addr,mem_wdata,mem_rdata);
endmodule
