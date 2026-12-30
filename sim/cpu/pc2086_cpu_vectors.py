# SPDX-License-Identifier: GPL-2.0-or-later
"""PC2086 vectors adapted from palim8086 88aa25f (original GPL notices retained).
The 468 shared directed expectations are independent semantic assertions;
the consumer selector expectations below are authored from 8086 byte-register encoding.
"""
REGISTERS=("ax","cx","dx","bx","sp","bp","si","di","es","cs","ss","ds","ip","flags")
def initial(**changes):
    result=dict.fromkeys(REGISTERS,0)
    result.update(cs=0x1000,ds=0x2000,ss=0x3000,es=0x4000,ip=0,sp=0x8000,flags=0xf002)
    result.update(changes)
    return result

def encode(case):
    values=[case['id'],case.get('delay',0),case.get('async',0),case.get('phase',0),case.get('scenario',0),
            case.get('limit',200000),case.get('count',0),len(case['ram']),len(case.get('query',[]))]
    values.extend(case['regs'][name] for name in REGISTERS)
    values.extend(value for pair in case['ram'] for value in pair)
    values.extend(case.get('query',[]))
    return ' '.join(map(str,values))+'\n'



def ram(regs,program,extra=()):
    memory={(((regs['cs']<<4)+((regs['ip']+i)&65535))&1048575):b for i,b in enumerate(program)}
    memory.update(dict(extra))
    return sorted([a,b] for a,b in memory.items())


def directed_cases():
    cases=[]
    for delay in (0,1,7):
      for async_mode in (0,1):
       for phase in range(6):
        for scenario in range(13):
            regs=initial(ax=0x1234,bx=0,flags=0xf202)
            program=[0x90]*20+[0xf4]
            extra=[];query=[]
            if scenario in (1,2,4,8):
                # Handler increments BX then IRET. Scenario8 admits an NMI
                # during this INTR handler's REP, with a separate vector.
                vector=2 if scenario in (2,4) else 0x20
                extra += [[vector*4,0x10],[vector*4+1,0],[vector*4+2,0],[vector*4+3,0x50],
                          [0x50010,0x43],[0x50011,0xcf]]
                query=list(range(0x37ffa,0x38000))
                if scenario==8:
                    isr=[0x43,0xb9,8,0,0xf3,0xa4,0xcf]
                    extra=[pair for pair in extra if pair[0] not in (0x50010,0x50011)]
                    extra += [[0x50010+i,b] for i,b in enumerate(isr)]
                    extra += [[8,0x30],[9,0],[10,0],[11,0x50],[0x50030,0x42],[0x50031,0xcf]]
            if scenario in (3,4):program=[0x9b,0x90,0xf4]
            if scenario in (5,6):
                program=([0xf0] if scenario==6 else [])+[0x01,0x06,0x01,0x01,0xf4]
                extra += [[0x20101,1]];query=[0x20101,0x20102]
            if scenario==7:
                program=[0xa3,0x01,0x01,0xf4]
                extra += [[0xffff0,0xb8],[0xffff1,0xfe],[0xffff2,0xca],[0xffff3,0xf4]]
                query=[0x20101,0x20102]
            if scenario==0:
                # odd memory/IO words at segment and port wrap, with immediateIO
                program=[0xa3,0xff,0xff,0xb8,0,0,0xa1,0xff,0xff,0xba,0xff,0xff,0xef,0xed,0xe6,0x20,0xe4,0x20,0xf4]
                query=[0x2ffff,0x20000]
            if scenario in (9,10):
                target=11 if scenario==9 else 13
                program=[0xb0,0x48,0xb9,0xff,0,0xd3,0xe3,0x2e,0xa2,target,0]+([] if scenario==9 else [0xeb,0])+[0x40,0xf4]
                query=[0x10000+target]
            if scenario==11:
                program=[0x26,0x3e]*12+[0xa1,0,1,0xf4]
                extra += [[0x20100,0xef],[0x20101,0xbe],[0x40100,0x34],[0x40101,0x12]]
            if scenario==12:
                regs['flags']=0xf102;program=[0x90,0x90,0xf4]
                handler=[0x55,0x89,0xe5,0x81,0x66,6,0xff,0xfe,0x5d,0x42,0xcf]
                extra += [[4,0x10],[5,0],[6,0],[7,0x50]]+[[0x50010+i,b] for i,b in enumerate(handler)]
            cases.append(dict(id=f'combined-s{scenario}-w{delay}-a{async_mode}-p{phase}',regs=regs,
                ram=ram(regs,program,extra),query=query,delay=delay,async_=async_mode,
                scenario=scenario,phase=phase,**{'async':async_mode}))
    return cases


def check_directed(case,observation):
    if not observation['passed']:return [observation['error']]
    errors=[];regs=dict(zip(REGISTERS,observation['regs']));s=case['scenario'];memory=dict(observation['ram'])
    def require(condition,message):
        if not condition:errors.append(message)
    require(observation['checked_clocks']>0 and observation['queue_checks']==observation['checked_clocks'],'properties not exercised')
    if s==0:
        require(regs['ax']==0x1234 and memory=={0x2ffff:0x34,0x20000:0x12},'memory/IO wrap result')
        require(observation['IO_reads']==3 and observation['IO_writes']==3,'IO lanes not exercised')
    if s in (1,2,4,8):
        require(regs['bx']==1 and regs['sp']==0x8000 and regs['cs']==0x1000,'handler/IRET result')
        require(observation['events']==(2 if s==8 else 1) and observation['acks']==(2 if s in (1,8) else 0),'external interrupt entry count')
        if s==8:require(regs['dx']==1,'nested NMI did not execute')
    if s in (3,4):require(len(observation['retire'])==(3 if s==3 else 5),'WAIT/IRET retirement count')
    if s in (5,6):
        require(observation['grants']==1,'RQ/GT did not grant and resume')
        require(memory=={0x20101:0x35,0x20102:0x12},'RMW after bus ownership return')
    if s==7:
        require(observation['reset_pulses']==1 and regs['cs']==0xffff and regs['ip']==4 and regs['ax']==0xcafe,'warm reset/recovery/boot vector')
    if s in (9,10):require(regs['ax']==(0x1249 if s==9 else 0x1247) and list(memory.values())==[0x48],'self modifying queue/redirect semantics')
    if s==11:require(regs['ax']==0xbeef,'long prefix chain/last segment override')
    if s==12:require(regs['dx']==1 and regs['flags']==0xf002 and regs['sp']==0x8000 and observation['events']==1,'TF clear in saved frame/IRET')
    return errors



def cases():
    regs = initial(ax=0xa011, cx=0xb122, dx=0xc233, bx=0xd344, sp=0xe455,
                   bp=0xf566, si=0x8677, di=0x9788, flags=0xf003)
    for opcode in (0x00, 0x01, 0x02, 0x03, 0x28, 0x29, 0x30, 0x31, 0x86, 0x87,
                   0x88, 0x89, 0x8a, 0x8b, 0xd0, 0xd1, 0xd2, 0xd3):
        for mode in range(4):
            for code in range(64):
                state = {**regs, 'cx': 0xb103} if opcode in (0xd2, 0xd3) else regs
                displacement = ([0x37] if mode == 1 else [0x57, 0x12]
                                if mode == 2 or (mode == 0 and code % 8 == 6) else [])
                program = [opcode, mode * 64 + code, *displacement, 0xf4]
                yield {'id': f'modrm-{opcode:02x}-{mode}-{code:02x}', 'regs': state,
                       'ram': ram(state, program), 'count': 1, 'delay': code % 3,
                       'async': code % 2}


