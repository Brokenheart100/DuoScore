"""Check the P2 engine run independently of the app. Uses P0 scoring only after prediction."""
from pathlib import Path
import sys

from tool.omr_probe.engine import load, save
from tool.verification.geometry import verify
from tool.verification.metrics import evaluate


def check(folder):
    verify(folder)
    evaluate(folder)
    metrics=load(folder/'metrics.json')
    runs=list(folder.glob('*/*/result.json'))
    assert len(runs)==71
    result=[load(p) for p in runs]
    assert all(x['status'] in {'ok','review','blank'} for x in result)
    assert all(len(x['trials'])<=3 for x in result)
    assert all(not t['hit'] and t['request']==t['effective'] for x in result for t in x['trials'])
    def sample(name):
        return load(folder/'auto1'/name/'result.json')
    for index in range(1,4):
        page=sample('mixed-book'+('' if index==1 else '_'+str(index)))
        single=sample(f'H{index}-1')
        for key in ['selected','reason','status']:
            assert page[key]==single[key]
    for k in ['mixed-page','outline','text-only','H1-scan','H2-scan','H3-scan']:
        assert len(sample(k)['trials'])==3
    for k in ['empty','empty_2']:
        assert sample(k)['status']=='blank' and not sample(k)['trials']
    assert all(v['pass'] for v in metrics['groups'].values())
    assert all(v['passed'] for v in metrics['comparisons'].values())
    assert metrics['fixed']==27 and metrics['stable']
    logs=list(folder.glob('*/*/*/engine.log'))
    assert len(logs)==sum(len(x['trials']) for x in result)
    assert all('exit=0' in f.read_text(encoding='utf8',errors='replace') for f in logs)
    save(folder/'checks.json',dict(pages=len(result),engineCalls=len(logs),
        blank=sum(x['status']=='blank' for x in result),
        fixed=metrics['fixed'],stable=metrics['stable'],reference='programmatic ledger, pending M1 review'))


if __name__=='__main__':
    check(Path(sys.argv[1]))
