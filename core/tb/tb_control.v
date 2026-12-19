`timescale 1ns/1ps
module tb_control;
    reg clk=0, rst=1;
    always #5 clk = ~clk;
    integer i, passed=0, failed=0;
    task check;
        input [31:0] actual, expected;
        input [191:0] label;
        begin
            if (actual !== expected || ^actual === 1'bx) begin
                failed = failed+1;
                $display("FAIL %s %0d got=%h expected=%h",label,i,actual,expected);
            end else begin
                passed = passed+1;
                $display("PASS %s %0d %h",label,i,actual);
            end
        end
    endtask
    reg [31:0] ins,x,y,store_data;
    wire [6:0] opcode=ins[6:0];
    wire reg_write,alu_src_a,alu_src_b,mem_write,mem_read,branch,jump,jalr;
    wire [2:0] imm_src;
    wire [1:0] result_src,alu_op;
    wire [14:0] controls={reg_write,imm_src,alu_src_a,alu_src_b,mem_write,mem_read,result_src,branch,jump,jalr,alu_op};
    wire [3:0] code,mask;
    wire [31:0] imm,result,wd,raw,load,plus4,npc;
    reg [2:0] f;
    reg [1:0] lane;
    reg enable,write,j,jr,take;
    wire taken;
    control_unit cu(opcode,reg_write,imm_src,alu_src_a,alu_src_b,mem_write,mem_read,result_src,branch,jump,jalr,alu_op);
    alu_decoder dec(alu_op,ins[14:12],ins[30],ins[5],code);
    imm_gen ig(ins,imm_src,imm);
    alu calc(x,imm,code,result);
    branch_unit br(enable,f,x,y,taken);
    lsu align(write,f,lane,store_data,raw,wd,mask,load);
    dmem #(.DEPTH(1)) ram(clk,write,mask,32'd0,wd,raw);
    next_pc path(32'd64,32'd35,32'd8,take,j,jr,plus4,npc);
    task seed;
        begin
            @(negedge clk); write=1; f=2; lane=0; store_data=32'haabbccdd;
            @(negedge clk); write=0; #1; check(raw,32'haabbccdd,"seed");
        end
    endtask
    initial begin
        write=0; i=0;
        ins=7'h33; #1; check(controls,15'b100000000000001,"R");
        ins=7'h13; #1; check(controls,15'b100001000000001,"I");
        ins=7'h03; #1; check(controls,15'b100001010100000,"Load");
        ins=7'h23; #1; check(controls,15'b000101100000000,"Store");
        ins=7'h63; #1; check(controls,15'b001000000010000,"Branch");
        ins=7'h6f; #1; check(controls,15'b110000001001000,"JAL");
        ins=7'h67; #1; check(controls,15'b100001001001100,"JALR");
        ins=7'h37; #1; check(controls,15'b101101000000010,"LUI");
        ins=7'h17; #1; check(controls,15'b101111000000000,"AUIPC");
        ins=7'h0f; #1; check(controls,15'b000000000000000,"NOP");

        ins=32'h00000073; #1; check(controls,0,"ecall");
        ins=32'h00100073; #1; check(controls,0,"ebreak");
        ins=32'hffffffff; #1; check(controls,0,"unknown");
        x=7; ins=32'hc0010093; #1; check(result,-1017,"addi -1024");
        x=-32; ins=32'h40315093; #1; check(result,-4,"srai");
        $display("SHIFT %h %h %h %h %h",ins,x,imm,code,result);
        for(i=0;i<8;i=i+1) begin
            {jr,j,take}=i; #1;
            check(plus4,68,"link");
            check(npc,jr ? 42 : (j || take ? 72 : 68),"priority");
        end
        x=32'hFFFFFFFF; y=32'h00000001; enable=1; f=0; #1; check(taken,0,"branch"); $display("BR %0d %h %h %h %h %h",$time,enable,f,x,y,taken);
        x=32'hFFFFFFFF; y=32'h00000001; enable=1; f=1; #1; check(taken,1,"branch"); $display("BR %0d %h %h %h %h %h",$time,enable,f,x,y,taken);
        x=32'hFFFFFFFF; y=32'h00000001; enable=1; f=2; #1; check(taken,0,"branch"); $display("BR %0d %h %h %h %h %h",$time,enable,f,x,y,taken);
        x=32'hFFFFFFFF; y=32'h00000001; enable=1; f=3; #1; check(taken,0,"branch"); $display("BR %0d %h %h %h %h %h",$time,enable,f,x,y,taken);
        x=32'hFFFFFFFF; y=32'h00000001; enable=1; f=4; #1; check(taken,1,"branch"); $display("BR %0d %h %h %h %h %h",$time,enable,f,x,y,taken);
        x=32'hFFFFFFFF; y=32'h00000001; enable=1; f=5; #1; check(taken,0,"branch"); $display("BR %0d %h %h %h %h %h",$time,enable,f,x,y,taken);
        x=32'hFFFFFFFF; y=32'h00000001; enable=1; f=6; #1; check(taken,0,"branch"); $display("BR %0d %h %h %h %h %h",$time,enable,f,x,y,taken);
        x=32'hFFFFFFFF; y=32'h00000001; enable=1; f=7; #1; check(taken,1,"branch"); $display("BR %0d %h %h %h %h %h",$time,enable,f,x,y,taken);
        x=32'hFFFFFFFF; y=32'h00000001; enable=0; f=0; #1; check(taken,0,"branch"); $display("BR %0d %h %h %h %h %h",$time,enable,f,x,y,taken);
        x=32'hFFFFFFFF; y=32'h00000001; enable=0; f=1; #1; check(taken,0,"branch"); $display("BR %0d %h %h %h %h %h",$time,enable,f,x,y,taken);
        x=32'hFFFFFFFF; y=32'h00000001; enable=0; f=2; #1; check(taken,0,"branch"); $display("BR %0d %h %h %h %h %h",$time,enable,f,x,y,taken);
        x=32'hFFFFFFFF; y=32'h00000001; enable=0; f=3; #1; check(taken,0,"branch"); $display("BR %0d %h %h %h %h %h",$time,enable,f,x,y,taken);
        x=32'hFFFFFFFF; y=32'h00000001; enable=0; f=4; #1; check(taken,0,"branch"); $display("BR %0d %h %h %h %h %h",$time,enable,f,x,y,taken);
        x=32'hFFFFFFFF; y=32'h00000001; enable=0; f=5; #1; check(taken,0,"branch"); $display("BR %0d %h %h %h %h %h",$time,enable,f,x,y,taken);
        x=32'hFFFFFFFF; y=32'h00000001; enable=0; f=6; #1; check(taken,0,"branch"); $display("BR %0d %h %h %h %h %h",$time,enable,f,x,y,taken);
        x=32'hFFFFFFFF; y=32'h00000001; enable=0; f=7; #1; check(taken,0,"branch"); $display("BR %0d %h %h %h %h %h",$time,enable,f,x,y,taken);
        x=32'h00000001; y=32'hFFFFFFFF; enable=1; f=0; #1; check(taken,0,"branch"); $display("BR %0d %h %h %h %h %h",$time,enable,f,x,y,taken);
        x=32'h00000001; y=32'hFFFFFFFF; enable=1; f=1; #1; check(taken,1,"branch"); $display("BR %0d %h %h %h %h %h",$time,enable,f,x,y,taken);
        x=32'h00000001; y=32'hFFFFFFFF; enable=1; f=2; #1; check(taken,0,"branch"); $display("BR %0d %h %h %h %h %h",$time,enable,f,x,y,taken);
        x=32'h00000001; y=32'hFFFFFFFF; enable=1; f=3; #1; check(taken,0,"branch"); $display("BR %0d %h %h %h %h %h",$time,enable,f,x,y,taken);
        x=32'h00000001; y=32'hFFFFFFFF; enable=1; f=4; #1; check(taken,0,"branch"); $display("BR %0d %h %h %h %h %h",$time,enable,f,x,y,taken);
        x=32'h00000001; y=32'hFFFFFFFF; enable=1; f=5; #1; check(taken,1,"branch"); $display("BR %0d %h %h %h %h %h",$time,enable,f,x,y,taken);
        x=32'h00000001; y=32'hFFFFFFFF; enable=1; f=6; #1; check(taken,1,"branch"); $display("BR %0d %h %h %h %h %h",$time,enable,f,x,y,taken);
        x=32'h00000001; y=32'hFFFFFFFF; enable=1; f=7; #1; check(taken,0,"branch"); $display("BR %0d %h %h %h %h %h",$time,enable,f,x,y,taken);
        x=32'h00000001; y=32'hFFFFFFFF; enable=0; f=0; #1; check(taken,0,"branch"); $display("BR %0d %h %h %h %h %h",$time,enable,f,x,y,taken);
        x=32'h00000001; y=32'hFFFFFFFF; enable=0; f=1; #1; check(taken,0,"branch"); $display("BR %0d %h %h %h %h %h",$time,enable,f,x,y,taken);
        x=32'h00000001; y=32'hFFFFFFFF; enable=0; f=2; #1; check(taken,0,"branch"); $display("BR %0d %h %h %h %h %h",$time,enable,f,x,y,taken);
        x=32'h00000001; y=32'hFFFFFFFF; enable=0; f=3; #1; check(taken,0,"branch"); $display("BR %0d %h %h %h %h %h",$time,enable,f,x,y,taken);
        x=32'h00000001; y=32'hFFFFFFFF; enable=0; f=4; #1; check(taken,0,"branch"); $display("BR %0d %h %h %h %h %h",$time,enable,f,x,y,taken);
        x=32'h00000001; y=32'hFFFFFFFF; enable=0; f=5; #1; check(taken,0,"branch"); $display("BR %0d %h %h %h %h %h",$time,enable,f,x,y,taken);
        x=32'h00000001; y=32'hFFFFFFFF; enable=0; f=6; #1; check(taken,0,"branch"); $display("BR %0d %h %h %h %h %h",$time,enable,f,x,y,taken);
        x=32'h00000001; y=32'hFFFFFFFF; enable=0; f=7; #1; check(taken,0,"branch"); $display("BR %0d %h %h %h %h %h",$time,enable,f,x,y,taken);
        x=32'h00000001; y=32'h00000001; enable=1; f=0; #1; check(taken,1,"branch"); $display("BR %0d %h %h %h %h %h",$time,enable,f,x,y,taken);
        x=32'h00000001; y=32'h00000001; enable=1; f=1; #1; check(taken,0,"branch"); $display("BR %0d %h %h %h %h %h",$time,enable,f,x,y,taken);
        x=32'h00000001; y=32'h00000001; enable=1; f=2; #1; check(taken,0,"branch"); $display("BR %0d %h %h %h %h %h",$time,enable,f,x,y,taken);
        x=32'h00000001; y=32'h00000001; enable=1; f=3; #1; check(taken,0,"branch"); $display("BR %0d %h %h %h %h %h",$time,enable,f,x,y,taken);
        x=32'h00000001; y=32'h00000001; enable=1; f=4; #1; check(taken,0,"branch"); $display("BR %0d %h %h %h %h %h",$time,enable,f,x,y,taken);
        x=32'h00000001; y=32'h00000001; enable=1; f=5; #1; check(taken,1,"branch"); $display("BR %0d %h %h %h %h %h",$time,enable,f,x,y,taken);
        x=32'h00000001; y=32'h00000001; enable=1; f=6; #1; check(taken,0,"branch"); $display("BR %0d %h %h %h %h %h",$time,enable,f,x,y,taken);
        x=32'h00000001; y=32'h00000001; enable=1; f=7; #1; check(taken,1,"branch"); $display("BR %0d %h %h %h %h %h",$time,enable,f,x,y,taken);
        x=32'h00000001; y=32'h00000001; enable=0; f=0; #1; check(taken,0,"branch"); $display("BR %0d %h %h %h %h %h",$time,enable,f,x,y,taken);
        x=32'h00000001; y=32'h00000001; enable=0; f=1; #1; check(taken,0,"branch"); $display("BR %0d %h %h %h %h %h",$time,enable,f,x,y,taken);
        x=32'h00000001; y=32'h00000001; enable=0; f=2; #1; check(taken,0,"branch"); $display("BR %0d %h %h %h %h %h",$time,enable,f,x,y,taken);
        x=32'h00000001; y=32'h00000001; enable=0; f=3; #1; check(taken,0,"branch"); $display("BR %0d %h %h %h %h %h",$time,enable,f,x,y,taken);
        x=32'h00000001; y=32'h00000001; enable=0; f=4; #1; check(taken,0,"branch"); $display("BR %0d %h %h %h %h %h",$time,enable,f,x,y,taken);
        x=32'h00000001; y=32'h00000001; enable=0; f=5; #1; check(taken,0,"branch"); $display("BR %0d %h %h %h %h %h",$time,enable,f,x,y,taken);
        x=32'h00000001; y=32'h00000001; enable=0; f=6; #1; check(taken,0,"branch"); $display("BR %0d %h %h %h %h %h",$time,enable,f,x,y,taken);
        x=32'h00000001; y=32'h00000001; enable=0; f=7; #1; check(taken,0,"branch"); $display("BR %0d %h %h %h %h %h",$time,enable,f,x,y,taken);

        seed;
        write=1; f=0; lane=1; store_data=32'hee; #1;
        check(mask,2,"SB mask"); check(wd,32'hee00,"SB bus");
        @(negedge clk); check(raw,32'haabbeedd,"SB word");
        $display("SB %h %h %h",mask,wd,raw);
        seed;
        write=1; f=1; lane=2; store_data=32'h1234; #1;
        check(mask,12,"SH mask"); check(wd,32'h12340000,"SH bus");
        @(negedge clk); check(raw,32'h1234ccdd,"SH word");
        $display("SH %h %h %h",mask,wd,raw);
        seed;
        f=0; lane=0; #1; check(mask,0,"no write"); check(load,32'hFFFFFFDD,"load"); $display("LOAD %h %h %h %h",f,lane,raw,load);
        f=4; lane=0; #1; check(mask,0,"no write"); check(load,32'h000000DD,"load"); $display("LOAD %h %h %h %h",f,lane,raw,load);
        f=1; lane=2; #1; check(mask,0,"no write"); check(load,32'hFFFFAABB,"load"); $display("LOAD %h %h %h %h",f,lane,raw,load);
        f=2; lane=0; #1; check(mask,0,"no write"); check(load,32'hAABBCCDD,"load"); $display("LOAD %h %h %h %h",f,lane,raw,load);
        f=5; lane=2; #1; check(mask,0,"no write"); check(load,32'h0000AABB,"load"); $display("LOAD %h %h %h %h",f,lane,raw,load);
        f=2; lane=3; #1; check(mask,0,"no write"); check(load,32'hAABBCCDD,"load"); $display("LOAD %h %h %h %h",f,lane,raw,load);
        f=1; lane=0; #1; check(mask,0,"no write"); check(load,32'hFFFFCCDD,"load"); $display("LOAD %h %h %h %h",f,lane,raw,load);

        for(i=0;i<4;i=i+1) begin
            @(negedge clk); write=1; f=0; lane=i; store_data=32'h12345680+i; #1;
            check(mask,1<<i,"byte mask"); check(wd,(128+i)<<(8*i),"byte bus");
        end
        @(negedge clk); write=0; #1; check(raw,32'h83828180,"all lanes");
        $display("SUMMARY passed=%0d failed=%0d",passed,failed);
        if (failed) $fatal(1,"Mismatch");
        $finish;
    end
endmodule
