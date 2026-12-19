# x1 and x2 hold consecutive terms
addi x2,x0,1
addi x3,x0,64
addi x4,x0,15
loop: sw x1,0(x3)
add x5,x1,x2
add x1,x2,x0
add x2,x5,x0
addi x3,x3,4
addi x10,x10,1
blt x10,x4,loop
done: beq x0,x0,done
