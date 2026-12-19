"""Two-pass assembler for the RV32I subset used by the lab programs."""
import re, sys
from pathlib import Path

def reg(x):
    if not re.fullmatch(r'x([0-9]|[12][0-9]|3[01])', x):
        raise ValueError(x)
    return int(x[1:])

def encode(pc, line, labels):
    op,d,a,c = re.split(r'[,()\s]+', line.strip(' )'))
    if op in ('beq','bne','blt','bge'):
        n = labels[c]-pc
        assert -4096 <= n < 4096 and n%2 == 0
        f = dict(beq=0,bne=1,blt=4,bge=5)[op]
        return (n>>12&1)<<31 | (n>>5&63)<<25 | reg(a)<<20 | reg(d)<<15 | f<<12 | (n>>1&15)<<8 | (n>>11&1)<<7 | 99
    if op in ('sw','sb','sh','lw','lbu','lb','jalr'):
        a,c = c,a
    dest,src = reg(d),reg(a)
    if op in ('add','sub','and','or','xor','slt','sltu'):
        f = ['add','sll','slt','sltu','xor','srl','or','and'].index('add' if op=='sub' else op)
        return (op=='sub')<<30 | reg(c)<<20 | src<<15 | f<<12 | dest<<7 | 51
    n = int(c,0)
    assert -2048 <= n <= 2047
    n &= 4095
    if op in ('sb','sh','sw'):
        return (n>>5)<<25 | dest<<20 | src<<15 | ['sb','sh','sw'].index(op)<<12 | (n&31)<<7 | 35
    if op in ('slli','srli','srai'):
        assert n < 32
        if op=='srai': n |= 1024
    f = dict(addi=0,andi=7,slli=1,srli=5,srai=5,lw=2,lbu=4,lb=0,jalr=0)[op]
    code = 3 if op.startswith('l') else 103 if op=='jalr' else 19
    return n<<20 | src<<15 | f<<12 | dest<<7 | code

def assemble(path):
    lines,labels = [],{}
    for raw in path.read_text().splitlines():
        line = raw.split('#')[0].strip()
        if ':' in line:
            label,line = line.split(':',1)
            assert label not in labels
            labels[label] = 4*len(lines)
        if line.strip(): lines.append(line.strip())
    words = []
    for i,line in enumerate(lines):
        if line.split()[0] in ('lui','auipc'):
            op,d,u = re.split(r'[,\s]+',line)
            assert 0 <= int(u,0) < 2**20
            word = int(u,0)<<12 | reg(d)<<7 | (55 if op=='lui' else 23)
        else:
            word = encode(i*4,line,labels)
        words.append(f'{word:08X}')
    path.with_suffix('.hex').write_text('\n'.join(words)+'\n')
    print(path,len(words),'words')

if __name__=='__main__':
    for name in sys.argv[1:]: assemble(Path(name))
