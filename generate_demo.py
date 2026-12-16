import csv
import numpy as np
rng = np.random.default_rng(20261129)
markers = ['myeloblast','promyelocyte','neutrophilic_myelocyte','neutrophilic_metamyelocyte','band_neutrophil','segmented_neutrophil','eosinophilic_myelocyte','eosinophilic_metamyelocyte','band_eosinophil','segmented_eosinophil']
n = 500
ages = np.arange(18,80)
p = np.where(ages<60,4.,1.); p /= p.sum()
age = rng.choice(ages,n,p=p)
gender = np.repeat([0,1],n//2)
cols = []
for mu,z,m in zip([.65,1.7,9,11,17,16,.4,.5,.5,1.2],[.30,.03,0,0,0,0,.45,.35,.38,.15],[.12,.08,.03,.02,.02,.01,.18,.15,.16,.06]):
    shape = 12 if mu>5 else 2
    x = np.round(rng.gamma(shape,mu/shape,n)*2)/2
    x[rng.random(n)<z] = 0
    x[rng.random(n)<m] = np.nan
    cols.append(x)
with open('synthetic_data.csv','w',newline='') as f:
    w=csv.writer(f); w.writerow(['ID','AGE','GENDER']+markers)
    for i in range(n): w.writerow([f'SIM{i+1:04d}',age[i],gender[i]]+['' if np.isnan(x[i]) else x[i] for x in cols])
