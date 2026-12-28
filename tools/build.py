import struct as S
P=S.pack
MASTER=b'Skyrim.esm\0'
O=lambda n:0x03000000|n     # own forms: index 3, after Skyrim, Dawnguard, Dragonborn
ID={k:O(0x800+i) for i,k in enumerate('''Main Scan SubduedFaction PrisonerFaction PrisonerCount Threshold RecoverPercent RegenPerSecond
InnocentBounty RewardBase RewardPerLevel SpellsCount KillOnHandover Cuffs Recipe SubdueMGEF SubdueAbility PowerMGEF Power Perk Wanted Message Satchel SlowMGEF Hold Package CaravanPrice ShopStock ShopScan MerchantChests CaravanChests ShopStockMax CaravanPerLevel CaravanNamedMult'''.split())}
z=lambda s:s.encode()+b'\0'
def sub(t,d=b''): assert len(d)<65536; return t.encode()+P('<H',len(d))+d
def rec(t,i,*subs,fl=0):
    d=b''.join(subs); return t.encode()+P('<IIIIHH',len(d),fl,i,0,44,0)+d
ws=lambda s:P('<H',len(s))+s.encode()
def props(p):
    b=P('<H',len(p))
    for k,v in p.items(): b+=ws(k)+b'\1\1'+P('<HhI',0,-1,v)   # object property, edited
    return b
def vmad(script,p,extra=b''): return sub('VMAD',P('<hhH',5,2,1)+ws(script)+b'\0'+props(p)+extra)
EQ,NE,GT,GE,LT,LE=0,0x20,0x40,0x60,0x80,0xA0
OR,GLOBAL=1,4
def ctda(fn,val,op=EQ,p1=0,p2=0,fl=0):
    v=P('<I',val) if fl&GLOBAL else P('<f',val)
    return sub('CTDA',P('<B3x',op|fl)+v+P('<HxxiiIIi',fn,p1,p2,0,0,-1))
glob=lambda n,ed,v:rec('GLOB',ID[n],sub('EDID',z(ed)),sub('FNAM',b'f'),sub('FLTV',P('<f',v)))
OB=sub('OBND',bytes(12)); 
def mgef(n,ed,full,script,p,cast,deliv,flags):
    w=[0]*38; w[0]=flags; w[3]=w[4]=0xffffffff; w[16]=1; w[17]=0xffffffff; w[20]=cast; w[21]=deliv; w[22]=0xffffffff; w[28]=0x3f800000
    return rec('MGEF',ID[n],sub('EDID',z(ed)),vmad(script,p),sub('FULL',z(full)),sub('DATA',P('<38I',*w)),sub('DNAM',b'\0'))
G={}
def add(t,r): G.setdefault(t,[]).append(r)
PLAYER=0x14
add('GLOB',glob('PrisonerCount','HEI_PrisonerCount',0))
add('GLOB',glob('Threshold','HEI_SubdueThreshold',0.10))
add('GLOB',glob('RecoverPercent','HEI_RecoverPercent',0.40))
add('GLOB',glob('RegenPerSecond','HEI_RegenPerSecond',1.0))
add('GLOB',glob('InnocentBounty','HEI_InnocentBounty',1000))
add('GLOB',glob('RewardBase','HEI_RewardBase',50))
add('GLOB',glob('RewardPerLevel','HEI_RewardPerLevel',10))
add('GLOB',glob('CaravanPrice','HEI_CaravanPrice',25))
add('GLOB',glob('CaravanPerLevel','HEI_CaravanPerLevel',5))
add('GLOB',glob('CaravanNamedMult','HEI_CaravanNamedMult',2))
add('GLOB',glob('ShopStockMax','HEI_ShopStockMax',8))
add('GLOB',glob('SpellsCount','HEI_SpellsCountAsWeapons',0))
add('GLOB',glob('KillOnHandover','HEI_CompleteBountiesOnHandover',1))
for n in('SubduedFaction','PrisonerFaction'):
    add('FACT',rec('FACT',ID[n],sub('EDID',z('HEI_'+n)),sub('DATA',P('<I',1)),sub('CRVA',bytes(20))))
NOUI=0x8000|0x10|0x200|0x400|0x800
add('MGEF',mgef('SubdueMGEF','HEI_SubduedEffect','Subdued','HEI_SubduedEffect',dict(PlayerRef=PLAYER,SubdueAbility=ID['SubdueAbility'],
  SubduedFaction=ID['SubduedFaction'],PrisonerFaction=ID['PrisonerFaction'],RecoverPercent=ID['RecoverPercent'],RegenPerSecond=ID['RegenPerSecond'],SubduedQuest=ID['Hold']),0,0,NOUI))
add('MGEF',mgef('PowerMGEF','HEI_ArrestPowerEffect','Arrest','HEI_ArrestPowerEffect',dict(Main=ID['Main'],PlayerRef=PLAYER),1,3,NOUI))
w=[0]*38; w[0]=2|4|0x10|0x200|0x800|0x8000; w[3]=w[4]=0xffffffff; w[17]=30; w[22]=0xffffffff; w[28]=0x3f800000
add('MGEF',rec('MGEF',ID['SlowMGEF'],sub('EDID',z('HEI_SubduedSlowEffect')),sub('FULL',z('Subdued')),sub('DATA',P('<38I',*w)),sub('DNAM',b'\0')))
def spel(n,ed,full,desc,etyp,ty,cast,deliv,rng,eff,mdob=None,more=b''):
    return rec('SPEL',ID[n],sub('EDID',z(ed)),OB,sub('FULL',z(full)),*( [sub('MDOB',P('<I',mdob))] if mdob else []),sub('ETYP',P('<I',etyp)),sub('DESC',z(desc)),
      sub('SPIT',P('<IIIfIIffI',0,0x200000,ty,0,cast,deliv,0,rng,0)),sub('EFID',P('<I',eff)),sub('EFIT',P('<fII',0,0,0)),more)
add('SPEL',spel('SubdueAbility','HEI_SubdueAbility','Subdued','',0x13F44,4,0,0,0,ID['SubdueMGEF'],more=sub('EFID',P('<I',ID['SlowMGEF']))+sub('EFIT',P('<fII',90,0,0))))
add('SPEL',spel('Power','HEI_ArrestPower','Arrest','Handcuff the subdued or unarmed person in front of you.',0x25BEE,3,1,3,350,ID['PowerMGEF'],0x10A046))
# Merchants only offer items matching their own category list, so the cuffs carry one
# keyword per kind of shop: general, tools, smith, hides, alchemist, food/inn, mage, clothing, weapons
SHOPKW=[0x914E9,0x914EE,0x914EC,0x914EA,0x8CDEB,0x8CDEC,0x8CDEA,0xA0E56,0x937A5,0xA0E57,0x937A2,0x8F95B,0x8F958]
add('MISC',rec('MISC',ID['Cuffs'],sub('EDID',z('HEI_Handcuffs')),OB,sub('FULL',z('Handcuffs')),sub('MODL',z('Armor\\Steel\\GauntletsSteelGO.nif')),
  sub('KSIZ',P('<I',len(SHOPKW))),sub('KWDA',P('<%dI'%len(SHOPKW),*SHOPKW)),sub('DATA',P('<If',10,0.25))))
add('CONT',rec('CONT',ID['Satchel'],sub('EDID',z('HEI_PossessionsSatchel')),vmad('HEI_Satchel',{}),sub('OBND',P('<6h',-48,-23,0,48,26,49)),
  sub('FULL',z("Captive's Possessions")),sub('MODL',z('Clutter\\Upperclass\\UpperChest01.nif')),sub('DATA',P('<Bf',0,0))))
add('COBJ',rec('COBJ',ID['Recipe'],sub('EDID',z('HEI_RecipeHandcuffs')),sub('COCT',P('<I',2)),sub('CNTO',P('<Ii',0x5ACE4,1)),sub('CNTO',P('<Ii',0x800E4,1)),
  sub('CNAM',P('<I',ID['Cuffs'])),sub('BNAM',P('<I',0x88105)),sub('NAM1',P('<H',3))))
add('FLST',rec('FLST',ID['Wanted'],sub('EDID',z('HEI_WantedFactions')),sub('LNAM',P('<I',0x1BCC0)),sub('LNAM',P('<I',0x43599))))
add('MESG',rec('MESG',ID['Message'],sub('EDID',z('HEI_ChallengeMessage')),sub('DESC',z('Halt! That person has committed no crime. Release them at once, or answer for it.')),
  sub('INAM',bytes(4)),sub('DNAM',P('<I',1)),sub('ITXT',z('Release them')),sub('ITXT',z('Refuse'))))
# ---- perk: (label, flags, owner conditions, target conditions); index = fragment number
KW,DEAD,CHILD,MATE,FAC,ITEM,GLB,GUARD,OUT,HAND,FIGHT=560,46,365,453,71,47,74,125,263,597,289
notheld=ctda(FAC,0,p1=ID['SubduedFaction'])+ctda(FAC,0,p1=ID['PrisonerFaction'])
hands=ctda(HAND,0,p1=1,fl=OR)+ctda(HAND,9,p1=1,fl=OR)+ctda(HAND,11,p1=1)+ctda(HAND,0,p1=0,fl=OR)+ctda(HAND,9,p1=0,fl=OR)+ctda(HAND,10,p1=0,fl=OR)+ctda(HAND,11,p1=0)
entries=[
 ('Handcuff',2,b'',ctda(FAC,1,p1=ID['SubduedFaction'])+ctda(DEAD,0)),
 ('Release Prisoner',0,b'',ctda(FAC,1,p1=ID['PrisonerFaction'])+ctda(DEAD,0)),
 ('Hand Over Prisoners',0,b'',ctda(GUARD,1)+ctda(DEAD,0)+ctda(GLB,0,op=GT,p1=ID['PrisonerCount'])+notheld),
 ('Handcuff',0,ctda(OUT,1)+ctda(ITEM,1,op=GE,p1=ID['Cuffs']),ctda(KW,1,p1=0x13794)+ctda(DEAD,0)+ctda(CHILD,0)+ctda(MATE,0)+notheld+hands),
 ('Sell Prisoners',0,b'',ctda(FAC,1,p1=0x72FE8,fl=OR)+ctda(FAC,1,p1=0x72FE9)+ctda(DEAD,0)+ctda(FIGHT,0)+ctda(GLB,0,op=GT,p1=ID['PrisonerCount'])+notheld)]
b=b''
for i,(lab,fl,own,tgt) in enumerate(entries):
    b+=sub('PRKE',P('<BBB',2,0,10-i))+sub('DATA',P('<BBB',14,9,2))
    if own:b+=sub('PRKC',b'\0')+own
    b+=sub('PRKC',b'\1')+tgt
    b+=sub('EPFT',b'\4')+sub('EPF2',z(lab))+sub('EPF3',P('<HH',fl,i))+sub('EPFD',bytes(4))+sub('PRKF')
fr=b'\2'+ws('HEI_ArrestPerk')+P('<H',len(entries))+b''.join(P('<I',i)+b'\1'+ws('HEI_ArrestPerk')+ws('Fragment_%d'%i) for i in range(len(entries)))
add('PERK',rec('PERK',ID['Perk'],sub('EDID',z('HEI_ArrestPerk')),vmad('HEI_ArrestPerk',dict(Main=ID['Main']),fr),sub('FULL',z('Arrest')),sub('DESC',b'\0'),sub('DATA',bytes([0,0,1,0,1])),b))
# ---- quests
mp=dict(PlayerRef=PLAYER,Cuffs=ID['Cuffs'],WristCuffs=0x10E039,Gold=0xF,ArrestPerk=ID['Perk'],ArrestPower=ID['Power'],SubdueAbility=ID['SubdueAbility'],
 SubduedFaction=ID['SubduedFaction'],PrisonerFaction=ID['PrisonerFaction'],ScanQuest=ID['Scan'],PrisonerCount=ID['PrisonerCount'],InnocentBounty=ID['InnocentBounty'],
 RewardBase=ID['RewardBase'],RewardPerLevel=ID['RewardPerLevel'],SpellsCountAsWeapons=ID['SpellsCount'],KillOnHandover=ID['KillOnHandover'],CaravanPrice=ID['CaravanPrice'],CaravanPerLevel=ID['CaravanPerLevel'],CaravanNamedMult=ID['CaravanNamedMult'],
 WantedFactions=ID['Wanted'],ChallengeMessage=ID['Message'],SatchelContainer=ID['Satchel'])
qex=P('<bHHH',2,0,0,0)  # no fragments, no file name, no alias scripts
add('QUST',rec('QUST',ID['Main'],sub('EDID',z('HEI_MainQuest')),vmad('HEI_Main',mp,qex),sub('FULL',z('Handcuffs and Custody')),sub('DNAM',P('<HBBII',0x111,0,0,0,0)),sub('NEXT'),sub('ANAM',P('<I',0))))
scan=(ctda(KW,1,p1=0x13794)+ctda(640,ID['Threshold'],op=LE,p1=24,fl=GLOBAL)+ctda(DEAD,0)+ctda(72,0,p1=7)+ctda(CHILD,0)+ctda(354,0)+ctda(MATE,0)
      +ctda(237,0)+ctda(700,0)+notheld)
al=b''
for i in range(10): al+=sub('ALST',P('<I',i))+sub('ALID',z('Subdue%d'%i))+sub('FNAM',P('<I',0x2222))+scan+sub('VTCK',bytes(4))+sub('ALED')
al+=sub('ALST',P('<I',10))+sub('ALID',z('NearestGuard'))+sub('FNAM',P('<I',0x222A))+ctda(GUARD,1)+ctda(DEAD,0)+ctda(FIGHT,0)+ctda(1,700,op=LE,p1=PLAYER)+notheld+sub('VTCK',bytes(4))+sub('ALED')
add('QUST',rec('QUST',ID['Scan'],sub('EDID',z('HEI_ScanQuest')),sub('DNAM',P('<HBBII',0x1008,0,0,0,0)),sub('NEXT'),sub('ANAM',P('<I',11)),al))
remap={0:0,2:1,4:2}   # list was written for the usual load order; ours is Skyrim, Dawnguard, Dragonborn
chests=[int(x,16) for x in open('chests.txt').read().split()]
chests=[remap[c>>24]<<24|c&0xffffff for c in chests]
assert len(set(chests))==len(chests); print('merchant chests',len(chests))
add('FLST',rec('FLST',ID['MerchantChests'],sub('EDID',z('HEI_MerchantChests')),*[sub('LNAM',P('<I',c)) for c in chests]))
add('FLST',rec('FLST',ID['CaravanChests'],sub('EDID',z('HEI_CaravanChestRefs')),*[sub('LNAM',P('<I',c)) for c in (0x7434C,0x74353,0x74355)]))
add('QUST',rec('QUST',ID['ShopStock'],sub('EDID',z('HEI_ShopStockQuest')),vmad('HEI_ShopStock',dict(PlayerRef=PLAYER,Cuffs=ID['Cuffs'],ShopScanQuest=ID['ShopScan'],
  CaravanChests=ID['CaravanChests'],ShopStockMax=ID['ShopStockMax']),qex),sub('DNAM',P('<HBBII',0x111,0,0,0,0)),sub('NEXT'),sub('ANAM',P('<I',0))))
sal=b''.join(sub('ALST',P('<I',i))+sub('ALID',z('Chest%d'%i))+sub('FNAM',P('<I',0x2222))+ctda(372,1,p1=ID['MerchantChests'])+ctda(ITEM,1,op=LT,p1=ID['Cuffs'])+sub('VTCK',bytes(4))+sub('ALED') for i in range(12))
add('QUST',rec('QUST',ID['ShopScan'],sub('EDID',z('HEI_ShopScanQuest')),sub('DNAM',P('<HBBII',0x1008,0,0,0,0)),sub('NEXT'),sub('ANAM',P('<I',12)),sal))
hal=b''.join(sub('ALST',P('<I',i))+sub('ALID',z('Subdued%d'%i))+sub('FNAM',P('<I',0x202))+sub('ALPC',P('<I',ID['Package']))+sub('VTCK',bytes(4))+sub('ALED') for i in range(16))
add('QUST',rec('QUST',ID['Hold'],sub('EDID',z('HEI_SubduedQuest')),vmad('HEI_SubduedQuest',{},qex),sub('DNAM',P('<HBBII',0x111,95,0,0,0)),sub('NEXT'),sub('ANAM',P('<I',16)),hal))
# Travel template, "near package start location": hold still, walk speed, overrides combat AI
proc=lambda t:sub(t)+sub('INAM',bytes(4))+sub('PDTO',bytes(8))
add('PACK',rec('PACK',ID['Package'],sub('EDID',z('HEI_StaggeredSubdued')),sub('PKDT',P('<IBBBBHH',0x2000,18,4,0,0,0,0)),sub('PSDT',bytes.fromhex('ffff00ffff00000000000000')),
  sub('QNAM',P('<I',ID['Hold'])),sub('PKCU',P('<III',3,0x16FAA,3)),sub('ANAM',z('Location')),sub('PLDT',P('<III',2,0,5)),
  sub('ANAM',z('Bool')),sub('CNAM',b'\0'),sub('ANAM',z('Bool')),sub('CNAM',b'\0'),sub('UNAM',b'\0'),sub('UNAM',b'\2'),sub('UNAM',b'\4'),sub('XNAM',b'\5'),proc('POBA'),proc('POEA'),proc('POCA')))
body=b'';n=0
for t in 'GLOB FACT MGEF SPEL CONT MISC COBJ PACK PERK QUST FLST MESG'.split():
    c=b''.join(G[t]); body+=b'GRUP'+P('<I',24+len(c))+t.encode()+P('<IIHH',0,0,0,0)+c; n+=len(G[t])+1
hd=rec('TES4',0,sub('HEDR',P('<fiI',1.7,n,0x900)),sub('CNAM',z('HEI')),sub('SNAM',z('Subdue, handcuff and turn in humanoid enemies.')),*[y for m in('Skyrim.esm','Dawnguard.esm','Dragonborn.esm') for y in(sub('MAST',z(m)),sub('DATA',bytes(8)))],fl=0x200)
open('../mod/HandcuffsAndCustody.esp','wb').write(hd+body); print(len(hd+body),'bytes',n)
