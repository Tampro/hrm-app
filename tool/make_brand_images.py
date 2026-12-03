"""Draws the T-ERP brand images into assets/branding (needs Pillow, Windows Segoe UI Bold).
Run: python tool/make_brand_images.py assets/branding
then: dart run flutter_launcher_icons && dart run flutter_native_splash:create
(flutter_native_splash rewrites ios/Runner/Info.plist and project.pbxproj with LF
line endings; keep only real changes)."""
import sys
from PIL import Image, ImageDraw, ImageFont
out=sys.argv[1]
S=1024
TOP=(126,87,194); BOT=(69,39,160)  # deep purple gradient (AppColors.accent #673AB7)
def bg():
    im=Image.new('RGB',(S,S))
    d=ImageDraw.Draw(im)
    for y in range(S):
        t=y/(S-1); d.line([(0,y),(S,y)],fill=tuple(int(a+(b-a)*t) for a,b in zip(TOP,BOT)))
    return im
font=ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',560)
sub=ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',150)
def mark(size, scale):
    """White 'T' with an 'ERP' tag, transparent, centred; scale = share of the canvas."""
    im=Image.new('RGBA',(S,S),(0,0,0,0)); d=ImageDraw.Draw(im)
    d.text((S/2,S*0.44),'T',font=font,fill='white',anchor='mm')
    d.rounded_rectangle([S*0.30,S*0.66,S*0.70,S*0.82],radius=40,fill=(255,255,255,255))
    d.text((S/2,S*0.74),'ERP',font=sub,fill=BOT+(255,),anchor='mm')
    m=im.resize((int(S*scale),)*2,Image.LANCZOS)
    c=Image.new('RGBA',(size,size),(0,0,0,0)); c.paste(m,((size-m.width)//2,(size-m.height)//2),m); return c
full=bg().convert('RGBA'); full.alpha_composite(mark(S,1.0)); full.convert('RGB').save(f'{out}/icon.png')
# adaptive foreground: content inside the 66% safe zone
mark(S,0.95).save(f'{out}/icon_foreground.png')
bg().save(f'{out}/icon_background.png')
# splash logo (Android 12 shows it inside a circle of 2/3 its size)
mark(S,0.9).save(f'{out}/splash.png')
mark(S,0.72).save(f'{out}/splash_android12.png')
