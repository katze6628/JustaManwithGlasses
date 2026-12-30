"""Fouten uit de spelproef (nl_bollenet) verwerken: dode straten en dingen die in de weg staan. Uitvoer uit/fix.json, groeit elke ronde"""
import json,os,pickle,numpy as np
from collections import Counter
F=json.load(open('uit/fix.json')) if os.path.exists('uit/fix.json') else dict(dood=[],weg=[],keer=[]); L=json.load(open('/tmp/bollenet.json')); N=pickle.load(open('uit/net.pkl','rb')); E=N['E']; T=Counter(); dood=set()
for s,w,x,z,t in L:
    T[(s,w)]+=1
    if s=='stoep' and w not in('bord','heg','muurtje'): continue
    if w in('geparkeerde auto','lantaarn','boom','schutting','muurtje','heg','bord'): F['weg'].append([x,z])
    elif s=='baan' and w in('huis','water','veel gras'): dood.add(int(t[0]))
    elif s=='kruising' and w in('huis','water'):
        a=min(t,key=lambda i:(E[int(i)]['frc']<=5,E[int(i)]['L'])); dood.add(int(a))
for i in dood:
    e=E[i]
    if e.get('syn') or e['niv']>0 or e['frc']<=4: print('niet dood',e['n'],[round(v) for v in e['p'][len(e['p'])//2]]); continue
    F['dood'].append([round(float(v),1) for v in e['p'][len(e['p'])//2]]+[round(float(e['p'][k][j]),1) for k in(len(e['p'])//4,3*len(e['p'])//4) for j in(0,1)])
json.dump(F,open('uit/fix.json','w')); print(T.most_common(20)); print('dode straten',len(F['dood']),'dingen weg',len(F['weg']))
