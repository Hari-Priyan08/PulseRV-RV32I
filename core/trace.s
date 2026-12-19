addi x2,x0,16
addi x1,x0,7
addi x5,x0,45
sw x5,8(x2)
lw x5,8(x2)
sw x5,-4(x2)
bne x1,x2,target
addi x6,x0,1
addi x6,x0,2
addi x6,x0,3
target: jalr x1,0(x5)
auipc x3,0x10000
done: beq x0,x0,done
