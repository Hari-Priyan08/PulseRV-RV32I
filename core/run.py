# Run from a Vivado command shell with Python 3
from pathlib import Path
import os, subprocess, sys
os.chdir(Path(__file__).resolve().parent)
def run(*args):
    print(' '.join(args),flush=True)
    subprocess.run(args,check=True)

suffix = '.bat' if os.name=='nt' else ''
run('xvlog'+suffix,'-sv','-d','XSIM','-i','rtl',*sorted(str(p) for folder in ['rtl','tb'] for p in Path(folder).glob('*.v')))
Path('results').mkdir(exist_ok=True)
for top in ['tb_control', 'tb_arith_core', 'run_p1', 'run_p2', 'run_p3', 'run_p4', 'run_trace']:
    run('xelab'+suffix,top,'-s',top,'-mt','off')
    runlog=Path('results')/(top+'.log')
    vcd=Path('rv32i.vcd')
    if vcd.exists() and top.startswith('run_'):
        vcd.rename(Path('results')/('previous_'+str(os.stat(vcd).st_mtime_ns)+'.vcd'))
    with runlog.open('w') as out:
        status=subprocess.run(['xsim'+suffix,top,'-runall'],stdout=out,stderr=subprocess.STDOUT)
    text=runlog.read_text(errors='replace')
    if status.returncode or 'failed=0' not in text or 'FAIL ' in text or 'TIMEOUT' in text:
        print(text[-1600:])
        sys.exit(1)
    if top.startswith('run_'):
        vcd.replace(Path('results')/(top+'.vcd'))
    print(top,[line for line in text.splitlines() if 'SUMMARY' in line])
