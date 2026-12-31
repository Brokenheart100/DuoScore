"""Audit M5 from Flutter timings and Windows process counters."""
import csv
import json
import math
import re
import statistics
import sys
from collections import Counter, defaultdict
from pathlib import Path
from p7_release import check_project

base = Path(sys.argv[1])


def read(path):
    return json.loads(path.read_text())


def counters(root):
    data = defaultdict(list)
    with (root/'private.csv').open() as f:
        for r in csv.DictReader(f):
            data[r['name']].append((float(r['time']),int(r['privateBytes'])/2**20))
    return data


def p95(values):
    return sorted(values)[math.ceil(.95*len(values))-1]


def plot(path, title, series):
    start = min(rows[0][0] for rows in series.values())
    duration = max(rows[-1][0] for rows in series.values())-start
    top = math.ceil(max(v for rows in series.values() for t,v in rows)/10)*10
    svg = ['<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 940 320">',
           '<rect width="940" height="320" fill="white"/>',
           '<g font-family="Segoe UI, sans-serif" font-size="13" fill="#203438">',
           f'<text x="14" y="22" font-size="15" font-weight="bold">{title}</text>']
    for i in range(6):
        y=260-42*i
        svg.extend([f'<path d="M65 {y} H905" stroke="#e4ebeb"/>',
            f'<text x="53" y="{y+4}" text-anchor="end">{top*i/5:g}</text>',
            f'<text x="{65+i*168}" y="280" text-anchor="middle">{round(duration*i/5)} s</text>'])
    for i,(name, rows) in enumerate(series.items()):
        color=['#047767','#c05529','#414db3','#956d10'][i]
        points=' '.join(f'{65+840*(t-start)/duration:.1f},{260-210*v/top:.1f}' for t,v in rows)
        svg.append(f'<polyline fill="none" stroke="{color}" stroke-width="1.3" points="{points}"/>')
        svg.append(f'<text x="{70+200*i}" y="306" fill="{color}">{name}</text>')
    svg.append('</g></svg>')
    (base/path).write_text(''.join(svg),encoding='utf-8')


def engine():
    root=base/'long'
    data=counters(root)
    phases=[read(root/f'{s}.json') for s in ('cancel','close','resume')]
    assert [p['published'] for p in phases]==[1,2,50]
    for i,p in enumerate(phases):
        assert not p['failed'] and not set(p['prior']).intersection(p['attempts']+p['calls'])
        assert p['prior']==list(range(1,i+1))
    assert phases[-1]['attempts']==list(range(3,51))
    assert [len(read(root/'samples.json')[str(i)]) for i in (1,25,50)]==[10]*3
    assert (root/'remaining.txt').read_text()=='[]'
    logs=list((root/'g-work').rglob('engine.log'))
    assert len(logs)==sum(len(p['calls']) for p in phases)
    ok=sum('exit=0' in line and 'cancelled=false' in line for line in (f.read_text(errors='ignore').strip().splitlines()[-1] for f in logs))
    assert ok==len(logs)-2
    plot('engine.svg','G / Recognition (MiB)',{k:data[k] for k in ['runner.exe','java.exe','python.exe','javac.exe']})
    return dict(elapsedMs=sum(p['elapsedMs'] for p in phases),calls=len(logs),completed=ok,
                stopsMs=[p['stopMs'] for p in phases[:2]],states=Counter(phases[-1]['statuses']),
                peaksMiB={k:max(v for t,v in rows) for k,rows in data.items()},archive=check_project(root/'G.duoscore'))


def playback(folder):
    app=folder/'app'
    log=(folder/'probe.log').read_text()
    first=[]
    launch=[]
    for i in range(1,4):
        start=int(re.search(rf'cold{i} start (\d+)',log)[1])
        s=(app/f'cold{i}.log').read_text()
        elapsed,ready=map(int,re.search(r'firstUs=(\d+) ready=(\d+)',s).groups())
        first.append(elapsed/1000)
        launch.append((ready-start)/1000)
    phases=read(app/'phases.json')
    assert len(phases)==3 and (folder/'remaining.txt').read_text()=='[]'
    assert (app/'scroll.log').read_text().rstrip().endswith('done')
    frames=list(csv.DictReader((app/'frames.csv').open()))
    data=counters(folder)['duoscore.exe']
    rounds=[]
    for row in phases:
        active=(row['end']-row['begin'])/1e6
        idle=(row['idle']-row['end'])/1e6
        assert 119.95<=active<=121 and idle>=29.95 and row['pages']==50
        t,mem=next(pair for pair in reversed(data) if pair[0]<=row['idle']/1e6)
        assert 0<=row['idle']/1e6-t<1
        timings=[float(f['totalUs'])/1000 for f in frames if int(f['round'])==row['round']]
        rounds.append(dict(duration=active,idle=idle,frames=len(timings),p95Ms=p95(timings),idleMiB=mem))
    by_second=defaultdict(list)
    for f in frames:
        by_second[int(f['timeUs'])//1000000].append(float(f['totalUs'])/1000)
    plot('frames.svg','G / Flutter total span (ms)',{'P95 per second':[(t,p95(v)) for t,v in by_second.items()],
        'Budget':[(min(by_second),33),(max(by_second),33)]})
    plot('private.svg','G / Windows private bytes (MiB)',{'duoscore.exe':data})
    return dict(firstMs=first,launchMs=launch,medianMs=statistics.median(first),
                launchMedianMs=statistics.median(launch),rounds=rounds,frames=len(frames),
                p95Ms=p95([float(f['totalUs'])/1000 for f in frames]),
                peakMiB=max(v for t,v in data),growthPct=100*(rounds[-1]['idleMiB']/rounds[0]['idleMiB']-1))


if __name__=='__main__':
    real=engine()
    print(real)
    if '--engine' not in sys.argv:
        ui=playback(base/'performance')
        print(ui)
        (base/'performance.json').write_text(json.dumps({'recognition':real,'playback':ui},indent=2))
        assert ui['medianMs']<=3000 and ui['peakMiB']<=1536 and ui['p95Ms']<=33 and ui['growthPct']<=15
