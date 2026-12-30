from pathlib import Path
import re, random
root=Path(__file__).resolve().parents[1]/'assets'
themes=[("#ead3ae","#b48764","wood"),("#c9aa84","#79573f","wood"),("#f0e8db","#aaa8a4","marble"),("#888d94","#353941","marble"),("#c2cbd0","#657580","flat"),("#e3e8cd","#72916c","flat"),("#a9bfd1","#385776","flat"),("#dedbd3","#88877f","flat"),("#f2dfaa","#ad8540","wood"),("#e0bba5","#945b52","wood")]
d=root/'boards'; d.mkdir(exist_ok=True)
for i,(light,dark,kind) in enumerate(themes):
 for name,color in [('light',light),('dark',dark)]:
  lines=[]
  if kind=='wood':
   for y in range(4,100,8):
    lines.append(f'<path d="M-5 {y} Q 22 {y-4} 49 {y} T 105 {y}" stroke="#513923" stroke-opacity=".035" stroke-width="1" fill="none"/>')
  if kind=='marble':
   lines=['<path d="M-8 19 Q 22 20 36 38 T 72 57 T 108 87 M-4 66 Q 18 53 37 61 T 79 71" fill="none" stroke="#f8f4e9" stroke-opacity=".18" stroke-width="1.5"/>',
          '<path d="M23 -4 Q 27 20 52 27 T 106 43 M38 38 Q 36 51 22 58" fill="none" stroke="#34353a" stroke-opacity=".12" stroke-width="1"/>']
  (d/f'{i}_{"light" if name=="light" else "dark"}.svg').write_text(f'<svg xmlns="http://www.w3.org/2000/svg" width="100" height="100" viewBox="0 0 100 100"><rect width="100" height="100" fill="{color}"/>'+''.join(lines)+'</svg>')
for style in range(1,6):
 d=root/'pieces_alt'/str(style); d.mkdir(parents=True,exist_ok=True)
 for f in (root/'pieces').glob('*.svg'):
  s=f.read_text(encoding='utf-8-sig')
  if style==1:
   s=s.replace('stroke-width="3.2"','stroke-width="4.2"').replace('#fff5df','#f2dbad').replace('#28241f','#382a20')
  elif style==2:
   s=s.replace('stroke-width="3.2"','stroke-width="2.2"').replace('stroke-width="2.4"','stroke-width="1.2"')
   s=re.sub(r'<ellipse[^>]*/>','',s)
  elif style==3:
   s=s.replace('stroke-linejoin="round"','stroke-linejoin="bevel"').replace('stroke-width="3.2"','stroke-width="2.8"').replace('#fff5df','#e3edf2')
   s=s.replace('M 29 78 Q 50 74 71 78 L 76 84 Q 77 88 72 89 L 28 89 Q 23 88 24 84 Z','M 29 77 L 71 77 L 77 86 L 72 90 L 28 90 L 23 86 Z')
  elif style==4:
   s=s.replace('#fff5df','#fffaf0').replace('stroke-width="3.2"','stroke-width="4.5"').replace('#28241f','#5c4936').replace('stroke-width="2.4"','stroke-width="1.5"')
  else:
   fill='#fff5df' if f.name.startswith('w') else '#403a34'
   a,b=('#fffdf0','#d5b881') if f.name.startswith('w') else ('#776754','#24211e')
   defs='<defs><linearGradient id="body" x1="0%" y1="0%" x2="100%" y2="100%"><stop offset="0%" stop-color="'+a+'"/><stop offset="100%" stop-color="'+b+'"/></linearGradient></defs>'
   s=s.replace('>\n<ellipse','>\n'+defs+'\n<ellipse',1)
   s=s.replace('fill="'+fill+'"','fill="url(#body)"').replace('fill="#292724"','fill="url(#body)"')
  (d/f.name).write_text(s,encoding='utf-8')
