`timescale 1ns/1ps
module imem #(
    parameter DEPTH     = 256,
    parameter INIT_FILE = "program.hex"
) (
    input  wire [31:0] addr,       // byte address
    output wire [31:0] instr
);
    reg [31:0] mem [0:DEPTH-1];

    initial $readmemh(INIT_FILE, mem);

    assign instr = mem[addr[31:2]];
endmodule
