import json,sys
from PIL import Image,ImageDraw
from haal import GEB
def ringen(g):
    if g['type']=='Polygon': return [g['coordinates']]
    if g['type']=='MultiPolygon': return g['coordinates']
    return []
def teken(g,x0,y0,x1,y1,s,uit,nwb=True):
    im=Image.new('RGB',(int((x1-x0)*s),int((y1-y0)*s)),(225,235,205)); d=ImageDraw.Draw(im); T=lambda r:[((p[0]-x0)*s,(y1-p[1])*s) for p in r]
    for c,k in(('begroeidterreindeel',(185,215,150)),('onbegroeidterreindeel',(225,215,200)),('waterdeel',(120,170,220)),('wegdeel',(150,150,150)),('overbruggingsdeel',(200,120,60))):
        for f in json.load(open(f'ruw/bgt_{g}_{c}.json')):
            kk=k
            if c=='wegdeel': kk={'voetpad':(200,200,200),'fietspad':(190,90,70),'rijbaan autosnelweg':(60,60,160),'rijbaan autoweg':(60,60,160),'rijbaan regionale weg':(80,60,60),'spoorbaan':(0,0,0),'OV-baan':(200,0,200)}.get(f['p'].get('functie'),(120,120,120) if 'rijbaan' in f['p'].get('functie','') else k)
            for r in ringen(f['g']): d.polygon(T(r[0]),fill=kk)
    for f in json.load(open(f'ruw/pand_{g}.json')):
        for r in ringen(f['g']): d.polygon(T(r[0]),fill=(130,60,50))
    im.save(uit)
if __name__=='__main__':
    for g in 'kz': teken(g,*GEB[g],.42,f'/tmp/k_{g}.png')
