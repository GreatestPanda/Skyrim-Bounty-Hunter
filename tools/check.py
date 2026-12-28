import sys,re,struct,glob;sys.path.insert(0,'.')
from dump import *
b=open('../mod/HandcuffsAndCustody.esp','rb').read();R=list(recs(b));ids={r[1]:r[0] for r in R}
assert len(ids)==len(R)
src={g.split('/')[-1][:-4]:open(g).read() for g in glob.glob('../mod/Source/Scripts/*.psc')}
typ=dict(Actor='ACHR',MiscObject='MISC',Perk='PERK',Spell='SPEL',Faction='FACT',Quest='QUST',GlobalVariable='GLOB',FormList='FLST',Message='MESG',Container='CONT',HEI_Main='QUST',HEI_SubduedQuest='QUST',Armor='ARMO')
van={0x14:'ACHR',0xF:'MISC',0x10E039:'ARMO'}
for t,i,fl,v,d in R:
    assert t=='TES4' or 0x03000800<=i<=0x03000FFF
    for s,x in subs(d):
        if s=='VMAD':
            n=struct.unpack_from('<H',x,6)[0];nm=x[8:8+n].decode();k=9+n;c=struct.unpack_from('<H',x,k)[0];k+=2;got={}
            for _ in range(c):
                n=struct.unpack_from('<H',x,k)[0];p=x[k+2:k+2+n].decode();k+=2+n+2;got[p]=struct.unpack_from('<I',x,k+4)[0];k+=8
            want=dict((b,a) for a,b in re.findall(r'^(\w+) Property (\w+) Auto',src[nm],re.M))
            assert set(want)==set(got),(nm,set(want)^set(got))
            for p,f in got.items(): assert (ids.get(f) or van.get(f))==typ[want[p]],(nm,p,hex(f))
            print(t,nm,'properties ok',len(got),'trailing',len(x)-k)
        if s=='CTDA': assert len(x)==32
print(len(R),'records ok')

b2=b
for t,i,fl,v,d in R:   # every own-form reference must resolve
    for s,x in subs(d):
        if s in('EFID','ALPC','QNAM','CNAM','LNAM') and len(x)==4:
            f=struct.unpack('<I',x)[0]; assert f<0x3000000 or f in ids,(t,s,hex(f))
i=24+struct.unpack_from('<I',b,4)[0];g=[]
while i<len(b): assert b[i:i+4]==b'GRUP';g.append(b[i+8:i+12].decode());i+=struct.unpack_from('<I',b,i+4)[0]
assert i==len(b);print('groups',g)
