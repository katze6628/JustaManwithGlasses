import json,numpy as np,struct,glob,pyproj,sys
T=pyproj.Transformer.from_crs(4978,7415,always_xy=True)
n=sys.argv[1]; k=json.load(open(f'ruw/dec/{n}.json')); b=open(f'ruw/dec/{n}.bin','rb').read()
print(json.dumps(k['nodes'])[:700]); print(json.dumps(k['meshes'])[:900])
print({q:v.get('type') or v for q,v in k['meta']['schema']['classes']['building']['properties'].items()}) if 'meta' in k and k['meta'].get('schema') else print(k['meta'].keys())
