"""Independent M3 audit from original raster and serialized Flutter placements."""
import json
from html import escape
import math
import sys
import zlib
from pathlib import Path
from collections import Counter, defaultdict

import numpy as np
from PIL import Image
from tool.verification.metrics import match
from tool.verification.p3_report import expected


def read(path):
    return json.loads(path.read_text(encoding="utf8"))


def grade(marks, mask, rules, pixels=None):
    invalid = defaultdict(set)
    boxes = []
    chords = defaultdict(list)
    for m in marks:
        uid = m["id"]
        if m.get("conflict"):
            invalid[uid].add("pending")
            continue
        x, y, w, h = m["bounds"]
        hx, _, hw, _ = m["head"]
        u = m["unit"]
        digit = m["digit"]
        axis = x + u * (.4 + .55 * abs(digit["alter"]))
        if abs(axis - hx - hw / 2) > rules["offset"] + .00001:
            invalid[uid].add("offset")
        if u < rules["minimum"]:
            invalid[uid].add("minimum")
        gap = rules["gap"]
        l, t, r, b = x - gap, y - gap, x + w + gap, y + h + gap
        if l < 0 or t < 0 or r > 600 or b > 800:
            invalid[uid].add("page")
        elif mask[math.floor(4*t):math.ceil(4*b), math.floor(4*l):math.ceil(4*r)].any():
            invalid[uid].add("ink")
        if pixels is not None:
            assert pixels[math.floor(4*y):math.ceil(4*(y+h)), math.floor(4*x):math.ceil(4*(x+w))].any()
        for left, top, right, bottom, other in boxes:
            if max(l,left) < min(r,right) and max(t,top) < min(b,bottom):
                invalid[uid].add("overlap")
                invalid[other].add("overlap")
        boxes.append((l,t,r,b,uid))
        chords[m["group"]].append(m)
    for group in chords.values():
        if len(group)>1:
            group.sort(key=lambda a:a["bounds"][1])
            assert all(a['ordinal']==i for i,a in enumerate(group))
            assert all("CDEFGAB".index(a["pitch"][0])+7*int(a["pitch"][-1]) >=
                       "CDEFGAB".index(b["pitch"][0])+7*int(b["pitch"][-1])
                       for a,b in zip(group,group[1:]))
    if pixels is not None:
        assert not np.any(mask & pixels), "painted glyph overlaps original"
        assert all(e == {"pending"} for e in invalid.values()), invalid
    return {k:sorted(v) for k,v in invalid.items()}


def comparison(root, pages):
    html = ["""<!DOCTYPE html><html lang="zh-CN"><meta charset="utf-8">
<title>DuoScore · P5 排版核对</title>
<style>
body{margin:3%;color:#183a3e;background:#f3f6f6;font:16px/1.6 "Microsoft YaHei",sans-serif}
a{color:#006e63;margin-right:16px}nav{position:sticky;top:0;background:#f3f6f6;padding:10px 0;z-index:1}
section{scroll-margin-top:60px}article{display:grid;grid-template-columns:1fr 1fr;gap:16px}
figure{margin:0;background:white;padding:10px}img{width:100%}summary{cursor:pointer}
table{border-collapse:collapse;width:100%;font-size:14px}td,th{padding:6px;border-bottom:1px solid #cadcda;text-align:left}
</style><h1>DuoScore · P5 排版核对</h1>
<p>上排使用相同的制谱记录。下排显示原稿占用图与 Audiveris 经音高校验后的结果。点击图像查看原尺寸。</p>
<nav>"""]
    html.extend(f'<a href="#{name}">{name}</a>' for name in pages)
    html.append('</nav>')
    for name, result in pages.items():
        folder = root / 'real' / name
        counts = result['counts']
        html.append(f'<section id="{name}"><h2>{name}</h2>'
                    f'<p>有效放置　P4 {counts["p4"]} / {counts["truth"]}　'
                    f'P5 {counts["p5"]} / {counts["truth"]}　'
                    f'真实链路原始音高正确且放置有效 {counts["raw_p5"]} / {counts["truth"]}　'
                    f'多检 {counts.get("extra", 0)}</p><article>')
        for stem, title in [('p4', 'P4 · 基础布局'), ('reference', 'P5 · 自适应排版'),
                            ('mask', '原稿占用图'), ('engine', 'P5 · 真实识别与音高校验')]:
            view = 'mask' if stem == 'mask' else stem + '-view'
            src = f'real/{name}/{view}.png'
            assert (root / src).exists()
            html.append(f'<figure><figcaption>{title}</figcaption><a href="{src}">'
                        f'<img loading="lazy" src="{src}" alt="{title}"></a></figure>')
        html.append('</article>')
        for run, label in [('reference', '制谱记录'), ('engine', '真实链路')]:
            html.append(f'<details><summary>{label} · 逐组候选评分</summary>'
                        '<p>评分越低越优。拒绝次数仅统计剪枝后实际检查的候选。</p>'
                        '<table><tr><th>符头 ID</th><th>方向</th><th>评分</th>'
                        '<th>碰原稿</th><th>碰标注</th><th>几何限制</th><th>未解原因</th></tr>')
            for t in read(folder / (run + '.json'))['trace']:
                direction = {'below': '下方', 'above': '上方', 'left': '左', 'right': '右',
                             'aboveLeft': '左上', 'aboveRight': '右上', 'belowLeft': '左下', 'belowRight': '右下'}.get(t['side'], '待处理')
                score = '-' if t['score'] is None else round(t['score'], 3)
                cells = (', '.join(t['ids']), direction, score, t['ink'],
                         t['occupied'], t['limits'], t['problem'] or '—')
                html.append('<tr>' + ''.join(f'<td>{escape(str(c))}</td>' for c in cells) + '</tr>')
            html.append('</table></details>')
        html.append('</section>')
    (root / 'index.html').write_text(''.join(html) + '</html>', encoding='utf8')


def report(root):
    totals=defaultdict(Counter)
    pages={}
    for path in sorted((root/"real").glob("*/reference.json")):
        folder=path.parent
        name=folder.name
        key=name.split("-")[0]
        ref=read(path)
        real=read(folder/"engine.json")
        source=read(folder/"result.json")
        truth=read(Path("test/fixtures/p0")/(name+".json"))
        assert source["meta"]["sha256"]==truth["sha256"]
        mask=np.array(Image.open(folder/"input.png"))<240
        assert mask.shape==(3200,2400)
        assert np.array_equal(mask.ravel(),np.frombuffer(zlib.decompress((folder/"ink.bin").read_bytes()),dtype=np.uint8))
        def check(run, stem):
            alpha=np.array(Image.open(folder/(stem+".png")))[:,:,3]>0
            return grade(run["marks"],mask,run["rules"],alpha)
        p4=grade(ref["base"],mask,ref["rules"])
        p5=check(ref,"reference")
        old=grade(real["base"],mask,real["rules"])
        current=check(real,"engine")
        answers={f'n{n["id"]}':n for n in truth["notes"]}
        observed={m["id"]:m for m in ref["marks"]}
        assert observed.keys()==answers.keys()
        for uid,m in observed.items():
            assert m["digit"]==expected(answers[uid]["pitch"])
        if name=="A1-1":
            differences=[]
            for start in range(1,41,4):
                group=[observed[f"n{i}"] for i in range(start,start+4)]
                baselines=[m["bounds"][1]+m["unit"]*(1.05+.31*max(0,m["digit"]["dots"])) for m in group]
                differences.append((max(baselines)-min(baselines))/6)
            assert sum(d<=.25 for d in differences)>=9
            print("First ten A1-1 runs, spread/s",differences)
        n=len(answers)
        counter=Counter(truth=n,p4=n-len(p4),p5=n-len(p5))
        actual={m["id"]:m for m in real["marks"]}
        for pair in match(truth["notes"],source["notes"]):
            a,p=pair["reference"],pair["prediction"]
            if not a or not p:
                counter[pair["status"]]+=1
                continue
            m=actual.get(p["uid"])
            if not m or m["digit"]!=expected(a["pitch"]):
                continue
            counter["converted"]+=1
            counter["engine_p4"]+=int(m["id"] not in old)
            counter["engine_p5"]+=int(m["id"] not in current)
            counter["raw_p5"]+=int(pair["status"]=="correct" and m["id"] not in current)
        pages[name]=dict(counts=counter,p4=p4,p5=p5,engine=current)
        totals[key].update(counter)
    assert len(pages)==9
    comparison(root, pages)
    for k,v in totals.items():
        print(k,dict(v))
        assert v["p5"]/v["truth"]>={"A1":.95,"A2":.95,"B":.85,"C":.9}[k]
    (root/"metrics.json").write_text(json.dumps(dict(totals=totals,pages=pages),indent=2),encoding="utf8")


if __name__=="__main__":
    report(Path(sys.argv[1]))