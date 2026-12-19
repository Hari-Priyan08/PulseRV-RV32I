`timescale 1ns/1ps
module tb_rv32i;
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
    parameter INIT_FILE="p1.hex", EXPECT_FILE="p1.expected";
    parameter LIMIT=500;
    rv32i_top #(.INIT_FILE(INIT_FILE)) dut(clk,rst);
    reg [31:0] prediction [0:99];
    reg [31:0] last_pc;
    integer cycles=0;
    reg done=0;
`ifdef XSIM
    // Portable VCD for standalone XSim, sampled just before each active edge.
    integer fd;
    initial begin
        fd=$fopen("rv32i.vcd","w");
        $fdisplay(fd,"$timescale 1ns $end");
        $fdisplay(fd,"$scope module core $end");
        $fdisplay(fd,"$var wire 32 s0 pc $end");
        $fdisplay(fd,"$var wire 32 s1 instr $end");
        $fdisplay(fd,"$var wire 32 s2 mem_addr $end");
        $fdisplay(fd,"$var wire 32 s3 mem_rdata $end");
        $fdisplay(fd,"$var wire 32 s4 mem_wdata $end");
        $fdisplay(fd,"$var wire 4 s5 wstrb $end");
        $fdisplay(fd,"$var wire 1 s6 mem_write $end");
        $fdisplay(fd,"$var wire 1 s7 mem_read $end");
        $fdisplay(fd,"$var wire 32 s8 rd_data $end");
        $fdisplay(fd,"$var wire 1 s9 reg_write $end");
        $fdisplay(fd,"$var wire 32 s10 pc_next $end");
        $fdisplay(fd,"$var wire 1 s11 branch_taken $end");
        $fdisplay(fd,"$var wire 32 s12 imm $end");
        $fdisplay(fd,"$var wire 4 s13 alu_ctrl $end");
        $fdisplay(fd,"$upscope $end");
        $fdisplay(fd,"$enddefinitions $end");
    end
    always @(negedge clk) begin
        #4;
        $fdisplay(fd,"#%0d",$time);
        $fdisplay(fd,"b%b s0",dut.pc);
        $fdisplay(fd,"b%b s1",dut.instr);
        $fdisplay(fd,"b%b s2",dut.mem_addr);
        $fdisplay(fd,"b%b s3",dut.mem_rdata);
        $fdisplay(fd,"b%b s4",dut.mem_wdata);
        $fdisplay(fd,"b%b s5",dut.wstrb);
        $fdisplay(fd,"b%b s6",dut.mem_write);
        $fdisplay(fd,"b%b s7",dut.mem_read);
        $fdisplay(fd,"b%b s8",dut.u_core.rd_data);
        $fdisplay(fd,"b%b s9",dut.u_core.reg_write);
        $fdisplay(fd,"b%b s10",dut.u_core.pc_next);
        $fdisplay(fd,"b%b s11",dut.u_core.branch_taken);
        $fdisplay(fd,"b%b s12",dut.u_core.imm);
        $fdisplay(fd,"b%b s13",dut.u_core.alu_ctrl);
    end
`endif
    initial begin
`ifndef XSIM
        $dumpfile("rv32i.vcd");
        $dumpvars(0,tb_rv32i);
`endif
        $readmemh(EXPECT_FILE,prediction);
        repeat(2) @(negedge clk);
        rst=0;
        while (!done && cycles<LIMIT) begin
            #4;
            last_pc=dut.u_core.u_pc.pc;
            $display("STEP %0d %h %h %h %h %h %h %h %h %h %h %h %h %h %h %h %h %h %h %h",cycles,last_pc,dut.instr,
                dut.u_core.rs1_data,dut.u_core.rs2_data,dut.u_core.imm,dut.u_core.alu_a,dut.u_core.alu_b,
                dut.mem_addr,dut.mem_wdata,dut.wstrb,dut.mem_rdata,dut.u_core.load_data,dut.u_core.rd_data,
                dut.u_core.pc_plus4,dut.u_core.pc_next,dut.u_core.alu_ctrl,dut.u_core.branch_taken,
                {dut.u_core.reg_write,dut.u_core.imm_src,dut.u_core.alu_src_a,dut.u_core.alu_src_b,
                 dut.mem_write,dut.mem_read,dut.u_core.result_src,dut.u_core.branch,dut.u_core.jump,
                 dut.u_core.jalr,dut.u_core.alu_op},clk);
            @(posedge clk); #1;
            cycles=cycles+1;
            if (!rst && last_pc==dut.u_core.u_pc.pc) begin
                done=1;
                if (dut.instr !== 32'h00000063) $fatal(1,"Unexpected PC hold");
            end
            @(negedge clk);
        end
        if(!done) $fatal(1,"TIMEOUT");
        for(i=0;i<32;i=i+1) check(dut.u_core.u_regfile.regs[i],prediction[i],"x");
        for(i=0;i<68;i=i+1) check(dut.u_dmem.mem[i],prediction[32+i],"mem");
`ifdef XSIM
        $fclose(fd);
`endif
        $display("CYCLES %0d",cycles);
        $display("SUMMARY passed=%0d failed=%0d",passed,failed);
        if (failed) $fatal(1,"Mismatch");
        $finish;
    end
endmodule
