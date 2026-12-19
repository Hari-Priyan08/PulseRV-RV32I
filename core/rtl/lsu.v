`timescale 1ns/1ps
module lsu(input mem_write, input [2:0] funct3, input [1:0] addr_lsb,
    input [31:0] store_data,mem_rdata, output reg [31:0] mem_wdata,
    output reg [3:0] wstrb, output reg [31:0] load_data);
    wire [7:0] octet = mem_rdata >> {addr_lsb,3'b000};
    wire [15:0] half = addr_lsb[1] ? mem_rdata[31:16] : mem_rdata[15:0];
    always @* begin
        wstrb = 0;
        mem_wdata = 0;
        if (mem_write) case (funct3)
            0: begin
                wstrb = 4'b0001 << addr_lsb;
                mem_wdata = {24'b0,store_data[7:0]} << {addr_lsb,3'b000};
            end
            1: begin
                wstrb = addr_lsb[1] ? 4'b1100 : 4'b0011;
                mem_wdata = {16'b0,store_data[15:0]} << {addr_lsb[1],4'b0000};
            end
            2: begin
                wstrb = 4'b1111;
                mem_wdata = store_data;
            end
            default: wstrb = 0;
        endcase
        case (funct3)
            0: load_data = {{24{octet[7]}},octet};
            1: load_data = {{16{half[15]}},half};
            2: load_data = mem_rdata;
            4: load_data = {24'b0,octet};
            5: load_data = {16'b0,half};
            default: load_data = 0;
        endcase
    end
endmodule
