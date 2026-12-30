# bolle.dat (zlib, voor de hulpscripts) opnieuw inpakken met brotli voor het spel
import struct,zlib,brotli
f=open('/home/claude/bolle/bolle.dat','rb'); u=b''
for i in range(4):
    n,m=struct.unpack('<II',f.read(8)); r=zlib.decompress(f.read(m)); c=brotli.compress(r,quality=11,lgwin=24); u+=struct.pack('<II',n,len(c))+c
open('/home/claude/gfx/assets/bolle/bolle.res.dat','wb').write(u); print(len(u))
