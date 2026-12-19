"""Render the published aggregates as offline SVGs. Python 3.9+, no packages."""
import csv
from html import escape
from pathlib import Path

HERE = Path(__file__).resolve().parent
CHARTS = {
    'clock': ('Same work, different executable paths', 'Wall time (s)', '', 0, 125, 25,
              'Clock / five fresh processes in sequence. A and B are paths; this is startup work.'),
    'startup': ('Time between two startup log events', 'Elapsed seconds', '', 0, 300, 60,
                'Earlier launcher settings. Creation-list queue report to startup drain; workloads changed.'),
    'memory': ('Small-copy allocation on the 6 GB card', 'Legacy (MiB)', 'Tight (MiB)', 0, 800, 200,
               'Series 40 / two diagnostics. Rows overlap. Backing dropped by 440 MiB; useful bytes were similar.'),
    'scale': ('Where render scale mattered', 'GPU active (ms)', 'Lighting (ms)', 0, 75, 15,
              'Series 40 / DLSS K, tight placement. Different scenes. These two timings overlap.'),
    'weave': ('Sharpening the same HDR inputs', 'Mean dispatch time (microseconds)', '', 0, 300, 60,
              'Weave / 560 exact checks. Tiled won 64 of 64 real pairs. Isolated filter timing.'),
    'scope': ('Program costs in two moving captures', 'Performance (ms)', 'Native (ms)', 0, 20, 5,
              'Scope / phase averages. DLSS is part of post processing. Different camera paths.'),
    'grove': ('The previous draw changed the timing result', 'Repeated (%)', 'Switched (%)', -6, 10, 2,
              'Grove 3 / relative duration change. Left of zero is faster. Only active writers shown.'),
    'tails': ('Typical frames and the slow tail', 'Median (ms)', '99th percentile (ms)', 0, 80, 20,
              'Historical captures, different workloads. Dashed line: 33.33 ms per frame for 30 FPS.'),
    'cedar': ('Different workloads on the same input script', 'Draws per frame', 'Dispatches per frame', 0, 6000, 1500,
              'Cedar / averages. A1 to F1: about 24% fewer draws and 15% more dispatches.'),
    'pressures': ('Samples over the card memory target', 'Count out of 1,800', '', 0, 1800, 450,
                   'Cedar / same count of observations, different routes. Zero means no over-target samples.'),
}


def render(key, rows):
    title, a, b, lo, hi, step, note = CHARTS[key]
    stride = 55 if b else 39
    bottom = 106 + stride * len(rows)
    height = bottom + 73
    blue, gold = '#56c9ef', '#ffbc69'
    def x(n):
        return 228 + 540*(n-lo)/(hi-lo)
    svg = [f'<svg xmlns="http://www.w3.org/2000/svg" role="img" viewBox="0 0 920 {height}" width="920" height="{height}">',
           f'<title>{escape(title)}</title><desc>{escape(note)}</desc>',
           '<rect width="100%" height="100%" rx="14" fill="#101e30"/>',
           '<g font-family="Segoe UI, Arial, sans-serif" fill="#f1f6fc">']
    def text(xx, yy, value, size=15, color='#f1f6fc', anchor='start', weight=400):
        svg.append(f'<text x="{xx:g}" y="{yy:g}" font-size="{size}" fill="{color}" text-anchor="{anchor}" font-weight="{weight}">{escape(str(value))}</text>')
    text(24,35,title,23,weight=700)
    text(893,33,'BTHW.VI   /   RESEARCH',12,'#a5bcd4','end',600)
    for offset,label,color in [(24,a,blue),(335,b,gold)]:
        if label:
            svg.append(f'<rect x="{offset}" y="55" width="13" height="13" rx="2" fill="{color}"/>')
            text(offset+22,67,label,15,color,weight=600)
    for tick in range(lo,hi+1,step):
        stroke = '#9fb7d0' if tick == 0 else '#324860'
        svg.append(f'<path d="M{x(tick):g} 103V{bottom}" stroke="{stroke}"/>')
        text(x(tick),95,tick,13,'#bdd0e5','middle')
    for i,row in enumerate(rows):
        y = 106 + stride * (i + 0.5)
        text(24,y+5,row['label'])
        for j,field in enumerate(('first','second') if b else ('first',)):
            val = row[field]
            n = float(val)
            assert lo <= n <= hi
            color = (blue,gold)[j]
            line = y + (j*22-11 if b else 0)
            svg.append(f'<rect x="{min(x(n),x(0)):g}" y="{line-7:g}" width="{abs(x(n)-x(0)):g}" height="14" rx="3" fill="{color}"/>')
            text(890,line+5,val,15,color,'end',600)
    if key == 'tails':
        svg.append(f'<path d="M{x(1000/30):g} 103V{bottom}" stroke="white" stroke-width="2" stroke-dasharray="4 4"/>')
    svg.append(f'<path d="M24 {bottom+12}H896" stroke="#324860"/>')
    text(24,bottom+43,note,15,'#bdd0e5')
    svg.append('</g></svg>')
    return ('\n'.join(svg)+'\n').encode()


def figures():
    with (HERE/'figures.csv').open(encoding='utf-8',newline='') as f:
        rows = list(csv.DictReader(f))
    assert {r['chart'] for r in rows} == set(CHARTS)
    for key in CHARTS:
        yield HERE/(key+'.svg'), render(key,[r for r in rows if r['chart']==key])


if __name__ == '__main__':
    for path, data in figures():
        if path.exists():
            if path.read_bytes() != data:
                raise SystemExit(f'{path.name} differs; review before replacing')
        else:
            with path.open('xb') as output:
                output.write(data)
        print(path.name,len(data))
