# Vergleicht beide Renderer punktweise: Median von Vulkan je Helligkeit im Browser-Renderer (nach tests/web.sh)
import subprocess, numpy as np
def bild(p): return np.frombuffer(subprocess.run(['ffmpeg','-v','error','-i',p,'-vf','scale=480:270','-f','rawvideo','-pix_fmt','rgb24','-'],capture_output=True).stdout,np.uint8).reshape(270,480,3).astype(float)
st=[0,4,8,16,24,36,48,64,84,108,136,170,210,256]; print('     '+' '.join(f'{a:4d}' for a in st[:-1]))
for n in 'n no o so s sw w nw'.split():
    v,g=bild(f'shots/v_{n}.jpg'),bild(f'shots/g_{n}.jpg')
    for t,(a,b) in (('Himmel',(0,130)),('Boden',(150,270))):
        for c in range(3):
            x,y=g[a:b,:,c].ravel(),v[a:b,:,c].ravel(); print(f'{n:3s}{t[0]}{"RGB"[c]}',' '.join(f'{np.median(y[(x>=p)&(x<q)]):4.0f}' if ((x>=p)&(x<q)).sum()>60 else '   .' for p,q in zip(st,st[1:])))
