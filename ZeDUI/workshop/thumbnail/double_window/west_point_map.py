"""West Point as the game's own map data has it (worldmap.xml, worldmap-forest.xml): features to west_point_map.pkl, then a look.
Usage: python west_point_map.py <folder>. The .pkl is the game's own data, so it stays out of the repo."""
import sys, pickle, xml.etree.ElementTree as ET
from PIL import Image, ImageDraw
M=r"E:\Project Zomboid\SteamApps\common\ProjectZomboid\media\maps\Muldraugh, KY"; out=sys.argv[1]
X0,Y0,X1,Y1=10400,5700,13200,8700; feats=[]
for f in ("worldmap-forest.xml","worldmap.xml"):
    root=None; cs=None
    for ev,el in ET.iterparse(M+"\\"+f,events=("start","end")):
        if ev=="start":
            if root is None: root=el; print(f,el.attrib)
            continue
        if el.tag!="cell": continue
        cs=300; cx,cy=int(el.get("x"))*cs,int(el.get("y"))*cs
        if X0-cs<=cx<=X1 and Y0-cs<=cy<=Y1:
            for ft in el.findall("feature"):
                pr={p.get("name"):p.get("value") for p in ft.iter("property")}
                rings=[[(cx+float(p.get("x")),cy+float(p.get("y"))) for p in c.findall("point")] for c in ft.iter("coordinates")]
                feats.append((pr,ft.find("geometry").get("type"),rings))
        root.clear()
print(len(feats)); pickle.dump(feats,open(out+r"\west_point_map.pkl","wb"))
k=.4; im=Image.new("RGB",(int((X1-X0)*k),int((Y1-Y0)*k)),(210,215,170)); d=ImageDraw.Draw(im)
for pr,t,r in feats:
    c=(90,140,80) if "natural" in pr else (60,130,160) if "water" in pr else {"primary":(200,20,40),"secondary":(120,120,120),"tertiary":(150,150,150),"trail":(170,120,60)}.get(pr.get("highway")) or ((255,255,255) if "railway" in pr else (30,40,30) if "building" in pr else None)
    if not c: continue
    p=[((x-X0)*k,(y-Y0)*k) for x,y in r[0]]
    if len(p)>2: d.polygon(p,fill=c)
for g in range(0,2800,400): d.text((g*k,2),str(X0+g),fill=(255,0,0)); d.text((2,g*k),str(Y0+g),fill=(255,0,0))
im.save(out+r"\west_point_map.png"); print(im.size)
