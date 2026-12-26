# Draws assets/images/forest.jpg, the snowy forest behind every page.
# Run: python3 tool/forest.py assets/images/forest.jpg (needs Pillow).
import math,random,sys
from PIL import Image,ImageDraw,ImageFilter
random.seed(11)
W,H=1600,1200
def tree(d,cx,cy,r,lit,rot):
    n=random.randint(15,19)
    for ring,(k,s) in enumerate(((1,.55),(.72,.8),(.42,1))):
        for i in range(n-ring*3):
            a=rot+ring*.35+2*math.pi*i/(n-ring*3)+random.uniform(-.09,.09)
            L=r*k*random.uniform(.85,1.1); steps=int(L/4)
            # light comes from the upper right
            sun=.55+.45*max(0,math.cos(a+math.pi/4))
            for j in range(2,steps):
                t=j/steps; x=cx+math.cos(a)*L*t; y=cy+math.sin(a)*L*t*.92+L*.10*t*t
                nl=L*.22*(1-t*.75)*random.uniform(.7,1.2)
                v=min(1,lit*sun*s*(.25+.85*t)*random.uniform(.6,1.25))
                c=(int(14+178*v),int(24+192*v),int(38+205*v))
                for side in(-1,1):
                    b=a+side*random.uniform(.55,.85)
                    d.line((x,y,x+math.cos(b)*nl,y+math.sin(b)*nl),fill=c,width=2 if t>.5 else 1)
img=Image.new('RGB',(W,H),(7,13,21))
trees=[]
y=-60
while y<H+120:
    x=-60+random.uniform(-40,40)
    while x<W+120:
        trees.append((x+random.uniform(-32,32),y+random.uniform(-32,32),random.uniform(88,150)));x+=118
    y+=92
random.shuffle(trees)
def clearing(x,y): # misty gap that runs down the right side
    return abs(x-(1080+190*math.sin(y/260)))
for k in range(2):
    layer=ImageDraw.Draw(img)
    for i,(x,y,r) in enumerate(trees):
        if (i%2)!=k: continue
        c=clearing(x,y)
        if c<130 and random.random()<.8: continue
        tree(layer,x,y,r*(.85+.25*k),(.5+.4*k)*min(1,.45+c/700),random.random()*6)
    if k==0: img=img.filter(ImageFilter.GaussianBlur(2.2)).point(lambda p:int(p*.6))
# mist
q=Image.new('L',(W//4,H//4),0);m=ImageDraw.Draw(q)
for yy in range(-40,H//4+40,14):
    x=(1080+190*math.sin(yy*4/260))/4; m.ellipse((x-46,yy-34,x+46,yy+34),fill=150)
q=q.filter(ImageFilter.GaussianBlur(30)).resize((W,H))
img=Image.composite(Image.new('RGB',(W,H),(58,98,138)),img,q)
img=img.filter(ImageFilter.GaussianBlur(.9)).point(lambda p:int(255*(p/255)**1.18))
img.save(sys.argv[1],quality=68,progressive=True)
