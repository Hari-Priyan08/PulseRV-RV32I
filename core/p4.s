# Copy DD CC BB AA 04 03 02 01 7F 00 FF 80 EE
lui x1,0xaabbd
addi x1,x1,-803
sw x1,0(x0)
lui x1,0x01020
addi x1,x1,772
sw x1,4(x0)
lui x1,0x80ff0
addi x1,x1,127
sw x1,8(x0)
addi x1,x0,238
sw x1,12(x0)
addi x2,x0,0
addi x3,x0,256
addi x4,x0,13
copy: lbu x5,0(x2)
sb x5,0(x3)
addi x2,x2,1
addi x3,x3,1
blt x2,x4,copy
lb x11,256(x0)
lbu x12,256(x0)
done: beq x0,x0,done
