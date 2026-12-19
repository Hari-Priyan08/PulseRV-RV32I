addi x1,x0,1071
addi x2,x0,462
loop: beq x1,x2,save
blt x1,x2,smaller
sub x1,x1,x2
bge x1,x0,loop
smaller: sub x2,x2,x1
beq x0,x0,loop
save: add x10,x1,x0
done: beq x0,x0,done
