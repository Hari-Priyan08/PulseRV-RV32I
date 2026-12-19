# Write 1 through 10, then sum the ten words.
addi x1,x0,1
addi x2,x0,0
addi x3,x0,11
setup: sw x1,0(x2)
addi x2,x2,4
addi x1,x1,1
blt x1,x3,setup
addi x2,x0,0
addi x4,x0,40
loop: lw x5,0(x2)
add x10,x10,x5
addi x2,x2,4
bne x2,x4,loop
done: beq x0,x0,done
