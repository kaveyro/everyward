# Mittlere Farbe von Himmel und Boden: python tests/mitte.py bild1 bild2 ...
import subprocess,sys,numpy as np
for n in sys.argv[1:]:
    a=np.frombuffer(subprocess.run(['ffmpeg','-v','error','-i',f'shots/{n}.jpg','-vf','scale=640:360','-f','rawvideo','-pix_fmt','rgb24','-'],capture_output=True).stdout,np.uint8).reshape(360,640,3)
    print(n,'Himmel',np.median(a[20:120],(0,1)),'Boden',np.median(a[250:],(0,1)))
