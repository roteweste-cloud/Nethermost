"""Bringt die Regalwand der Sammlung auf die Aufteilung von ansicht/sammlung.gd: python tools/bilder/sammlung.py
Links wird die Bretterwand breiter, rechts beginnt die Schiefertafel tiefer, darueber haengt die Laterne. Zahlen: x und y im Spiel (1280 x 800, das Bild reicht von -71 bis 1351), abgelesen in einer 1600 breiten Ansicht."""
import cv2
import numpy as np
from wahlbild import ROH, W, lies
B, H = 2048, 1152; G = H / 800; X0 = -(B / G - 1280) / 2
im = cv2.resize(lies(ROH / "gemini/feinschliff/sammlung.jpeg"), (3200, 1800), interpolation=cv2.INTER_AREA).astype(np.float32)
QX, ZX = [0, 65, 130, 300, 1020, 1032, 1062, 1068, 1095, 1122, 1160, 1380, 1418, 1442, 1475, 1535, 1600], [X0, -25, 16, 167, 896, 904, 929, 931, 934, 957, 990, 1235, 1268, 1290, 1300, 1338, 1351 - .2]
QY, ZY = [0, 45, 100, 700, 805, 860, 900], [0, 10, 40, 660, 758, 792, 800]
TY, TZ = [0, 45, 100, 122, 128, 155, 185, 720, 750, 776, 805, 860, 900], [0, 10, 40, 124, 127, 148, 174, 752, 778, 792, 794, 797, 800]      # rechts: die Tafel
x = np.arange(B) / G + X0; y = np.arange(H) / G; kx = np.interp(x, ZX, QX) * 2; X, Y = np.meshgrid(kx, np.interp(y, ZY, QY) * 2); _, T = np.meshgrid(kx, np.interp(y, TZ, TY) * 2)
rechts = x > 930; Y[:, rechts] = T[:, rechts]
laterne = im[200:640, 200:480].copy()      # Haken, Laterne und ihr Schein auf den Brettern
wand = im.copy(); wand[180:660, 256:500] = im[180:660, 500:744][:, ::-1]; wand[190:430, 190:256] = im[700:940, 190:256]; naht = np.zeros(im.shape[:2], np.float32); naht[206:640, 262:480] = 1; naht[206:414, 196:262] = 1; naht = np.clip(cv2.GaussianBlur(naht, (0, 0), 5), 0, 1)[..., None]; im = im * (1 - naht) + wand * naht
o = cv2.remap(im, X.astype(np.float32), Y.astype(np.float32), cv2.INTER_LINEAR)
# Laterne ueber der Tafel: freigestellt durch weichen Umriss, etwas kleiner
m = np.zeros(laterne.shape[:2], np.uint8); cv2.fillPoly(m, [np.array([(166, 28), (196, 28), (208, 60), (206, 100), (230, 140), (252, 150), (262, 240), (250, 345), (244, 408), (106, 408), (98, 345), (92, 170), (110, 140), (140, 110), (142, 66)])], 1); m = cv2.GaussianBlur(m.astype(np.float32), (0, 0), 2.2)
f = .5 * G; b, h = round(280 * f * .66), round(440 * f * .66); l, m = cv2.resize(laterne, (b, h), interpolation=cv2.INTER_AREA), cv2.resize(m, (b, h), interpolation=cv2.INTER_AREA)[..., None]; px, py = round((1114 - X0) * G - b * .62), round(2 * G); f = o[py:py + h, px:px + b]; o[py:py + h, px:px + b] = f * (1 - m) + l * m
cv2.imencode(".jpg", o.clip(0, 255).astype(np.uint8), [cv2.IMWRITE_JPEG_QUALITY, 91])[1].tofile(str(W / "kunst/ort/sammlung.jpg"))
