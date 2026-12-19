`timescale 1ns/1ps
module run_p1;
    tb_rv32i #(.INIT_FILE("p1.hex"),.EXPECT_FILE("p1.expected")) test();
endmodule
module run_p2;
    tb_rv32i #(.INIT_FILE("p2.hex"),.EXPECT_FILE("p2.expected")) test();
endmodule
module run_p3;
    tb_rv32i #(.INIT_FILE("p3.hex"),.EXPECT_FILE("p3.expected")) test();
endmodule
module run_p4;
    tb_rv32i #(.INIT_FILE("p4.hex"),.EXPECT_FILE("p4.expected")) test();
endmodule
module run_trace;
    tb_rv32i #(.INIT_FILE("trace.hex"),.EXPECT_FILE("trace.expected")) test();
endmodule
