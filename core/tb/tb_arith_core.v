`timescale 1ns/1ps
module tb_arith_core;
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
    arith_core dut(clk,rst);
    reg [31:0] prediction [0:31];
    wire [31:0] x0 = dut.u_regfile.regs[0];
    initial begin
        $readmemh("arith.expected",prediction);
        repeat(2) @(negedge clk);
        rst=0;
        for(i=0;i<14;i=i+1) begin
            #4;
            $display("ARITH %0d %h %h %h %h %h %h %h %h",i,dut.pc,dut.instr,dut.reg_write,dut.rd,dut.rd_data,x0,dut.imm,dut.alu_ctrl);
            if(i==13) check(dut.reg_write,1,"x0 write requested");
            @(negedge clk);
        end
        for(i=0;i<32;i=i+1) check(dut.u_regfile.regs[i],prediction[i],"x");
        $display("SUMMARY passed=%0d failed=%0d",passed,failed);
        if (failed) $fatal(1,"Mismatch");
        $finish;
    end
endmodule
