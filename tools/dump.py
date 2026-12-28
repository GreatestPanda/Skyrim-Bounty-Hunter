import struct,sys,zlib
def subs(d):
    i=0;big=None
    while i<len(d):
        s=d[i:i+4].decode('latin1');n=struct.unpack_from('<H',d,i+4)[0];i+=6
        if s=='XXXX': big=struct.unpack_from('<I',d,i)[0];i+=n;continue
        if big is not None:n=big;big=None
        yield s,d[i:i+n];i+=n
def recs(b,i=0,e=None):
    e=e or len(b)
    while i<e:
        t=b[i:i+4].decode('latin1');n=struct.unpack_from('<I',b,i+4)[0]
        if t=='GRUP': yield from recs(b,i+24,i+n);i+=n
        else:
            fl,fid,vc,ver,unk=struct.unpack_from('<IIIHH',b,i+8);d=b[i+24:i+24+n]
            if fl&0x40000:d=zlib.decompress(d[4:])
            yield t,fid,fl,ver,d;i+=24+n
if __name__=='__main__':
    want=sys.argv[2];lim=int(sys.argv[3]);pat=sys.argv[4].encode() if len(sys.argv)>4 else b''
    for t,f,fl,v,d in recs(open(sys.argv[1],'rb').read()):
        if t==want and pat in d and lim>0:
            lim-=1;print(t,'%08X fl=%X v=%d'%(f,fl,v))
            for s,x in subs(d): print('  ',s,len(x),x[:180].hex(' ',4),repr(x[:180]) if any(65<=c<123 for c in x) and len(x)>4 else '')
