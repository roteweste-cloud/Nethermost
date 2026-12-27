"""Packt einen Windows-Export als ZIP mit einem Ordner Nethermost. Aufruf: packe_windows.py <Ordner> <Ziel.zip>"""
import os, sys, zipfile
quelle, ziel = sys.argv[1:3]
with zipfile.ZipFile(ziel, "w", zipfile.ZIP_DEFLATED, compresslevel=6) as z:
    for d in sorted(os.listdir(quelle)): z.write(os.path.join(quelle, d), "Nethermost/" + d)
print("Archiv: %s %d MB" % (os.path.basename(ziel), os.path.getsize(ziel) >> 20))
