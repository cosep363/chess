from pathlib import Path
root=Path(__file__).resolve().parents[1]/'assets'/'pieces_alt'
shapes={
 2:{
 'p':'<circle cx="50" cy="30" r="12"/><path d="M41 43 L59 43 L64 67 L70 77 L30 77 L36 67 Z"/>',
 'n':'<path d="M29 77 L37 58 L45 49 L30 52 L24 44 L34 33 L45 25 L48 15 L58 23 Q79 37 72 58 L66 77 Z"/><circle cx="43" cy="36" r="2" fill="INK"/>',
 'b':'<path d="M50 13 Q70 31 62 44 L55 52 L65 70 L72 77 L28 77 L35 70 L45 52 L38 44 Q30 31 50 13 Z"/><path d="M47 34 L56 25" fill="none" stroke="INK"/>',
 'r':'<path d="M28 18 L38 18 L38 28 L45 28 L45 18 L55 18 L55 28 L62 28 L62 18 L72 18 L69 41 L61 45 L66 76 L34 76 L39 45 L31 41 Z"/>',
 'q':'<path d="M27 30 L39 42 L50 20 L61 42 L73 30 L65 61 L70 77 L30 77 L35 61 Z"/><circle cx="27" cy="27" r="4"/><circle cx="50" cy="17" r="4"/><circle cx="73" cy="27" r="4"/>',
 'k':'<path d="M45 12 L55 12 L55 20 L63 20 L63 28 L55 28 L55 35 Q73 34 70 47 L59 57 L68 77 L32 77 L41 57 L30 47 Q27 34 45 35 L45 28 L37 28 L37 20 L45 20 Z"/>'},
 3:{
 'p':'<path d="M41 20 L59 20 L64 31 L57 42 L43 42 L36 31 Z M43 44 L57 44 L64 68 L70 77 L30 77 L36 68 Z"/>',
 'n':'<path d="M28 77 L37 57 L44 48 L28 51 L22 43 L35 31 L45 25 L47 13 L59 22 L72 34 L77 48 L68 77 Z"/><path d="M40 35 L46 35 L43 40 Z" fill="INK"/>',
 'b':'<path d="M50 12 L65 29 L62 42 L54 52 L64 69 L71 77 L29 77 L36 69 L46 52 L38 42 L35 29 Z"/><path d="M46 35 L56 24" stroke="INK" fill="none"/>',
 'r':'<path d="M27 18 L39 18 L39 29 L45 29 L45 18 L55 18 L55 29 L61 29 L61 18 L73 18 L69 42 L61 48 L67 76 L33 76 L39 48 L31 42 Z"/>',
 'q':'<path d="M25 27 L39 41 L50 17 L61 41 L75 27 L65 60 L70 77 L30 77 L35 60 Z"/>',
 'k':'<path d="M45 11 L55 11 L55 19 L63 19 L63 28 L55 28 L55 35 L71 39 L73 48 L59 57 L68 77 L32 77 L41 57 L27 48 L29 39 L45 35 L45 28 L37 28 L37 19 L45 19 Z"/>'}}
for style, pieces in shapes.items():
 d=root/str(style); d.mkdir(parents=True,exist_ok=True)
 for color in 'wb':
  fill='#fff1d7' if color=='w' else '#34302d'
  ink='#33271e' if color=='w' else '#e0c69c'
  stroke='#302821' if color=='w' else '#141519'
  for kind,shape in pieces.items():
   shape=shape.replace('INK',ink)
   base='<path d="M28 77 L72 77 L78 86 L73 90 L27 90 L22 86 Z"/>' if style==3 else '<path d="M29 76 Q50 72 71 76 L77 84 Q78 89 72 89 L28 89 Q22 89 23 84 Z"/>'
   extra='<path d="M30 83 L70 83" stroke="'+ink+'" fill="none" stroke-width="1.5"/>'
   svg=f'<svg xmlns="http://www.w3.org/2000/svg" width="100" height="100" viewBox="0 0 100 100"><ellipse cx="50" cy="89" rx="29" ry="4" fill="#000" opacity=".17"/><g fill="{fill}" stroke="{stroke}" stroke-width="2.8" stroke-linejoin="{"bevel" if style==3 else "round"}" stroke-linecap="round">{shape}{base}</g>{extra}</svg>'
   (d/f'{color}{kind}.svg').write_text(svg,encoding='utf-8')
