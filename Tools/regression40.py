"""Run packaged Godot checks under their own profiles. Never use the player's saves."""
from pathlib import Path
import argparse
import hashlib
import os
import re
import shutil
import subprocess
import sys
import tempfile
import time
from concurrent.futures import ThreadPoolExecutor

BASE = Path(__file__).resolve().parents[1]
DEV = BASE / 'CityTest'
OUT = BASE / 'Study' / 'Regression40'
# A zero process status alone is not a test verdict.
QUICK = [
    ('控制权与补给', 'handoff', '--story28 --audit40', 'AUDIT40'),
    ('一、二章剧情', 'story', '--story28', 'STORY28'),
    ('联络塔上行', 'up', '--path --auto15 --from 2 --to 3 --direct --hz 60', 'QA15'),
    ('机房与夕阳', 'route', '--path --route38', 'ROUTE38'),
]
FULL = QUICK + [
    ('水坝钢梯和浅水池净空', 'clip60', '--clip60', 'CLIP60'),
    ('分层底图与探索迷雾', 'atlas48', '--atlas48 --story28', 'ATLAS48'),
    ('白柱登记与传送', 'pillar47', '--pillar47 --story28', 'PILLAR47'),
    ('开发者模式与重置', 'dev44', '--story28 --dev44', 'DEV44'),
    ('雪原至发电所', 'snow45', '--path --auto15 --from 0 --to 1 --direct --hz 20 --fast', 'QA15'),
    ('泵房屋顶上行', 'roof45', '--path --auto15 --from 1 --to 2 --direct --hz 20 --fast', 'QA15'),
    ('泵房屋顶返程', 'return45', '--path --auto15 --from 2 --to 1 --direct --hz 20 --fast', 'QA15'),
    ('全程十四站巡游', 'tour46', '--path --auto15 --from 0 --to 13 --hz 20 --fast', 'QA15'),
    ('顶层至寺院返程', 'reverse46', '--path --auto15 --from 13 --to 3 --direct --hz 20 --fast', 'QA15'),
    ('倒楼与金泽同行', 'breach', '--story28 --ep41', 'EP41'),
    ('十次卸载', 'release', '--story28 --audit40 --lifetime', 'AUDIT40'),
    ('浴室播放与跳过', 'film', '--story28 --film36', 'QA36'),
    ('分食原片与成影仪衔接', 'share', '--story28 --share61', 'QA61'),
    ('浴室缺片回退', 'fallback', '--story28 --film36 --missing36', 'QA36'),
    ('生存探索与读档', 'trek', '--path --trip19', 'JOURNEY19'),
    ('联络塔下行', 'down', '--path --auto15 --from 3 --to 2 --direct --hz 60', 'QA15'),
    ('联络塔加速 20 Hz', 'fast', '--path --auto15 --from 2 --to 3 --direct --hz 20 --fast', 'QA15'),
    ('联络塔手动上下行', 'tower', '--path --lift', 'END'),
    ('斜行升降台', 'carrier', '--path --incline37', 'LIFT37'),
    ('步行与同伴', 'walk', '--path --walk25', 'WALK25'),
    ('同伴行为', 'pair', '--path --pair21', 'WALK21'),
    ('上下车', 'mount', '--path --mount23', 'MOUNT23'),
    ('乘车动作', 'ride', '--path --ride24', 'RIDE24'),
    ('驾驶接管', 'control', '--path --controls15', 'QA15'),
    ('飞行', 'flight', '--path --flight', 'FLIGHT'),
    ('重力与落地', 'drop', '--path --drop15', 'QA15'),
    ('全路网', 'path', '--path', 'SAMPLES'),
    ('天气与光照', 'sky', '--path --climate27', 'CLIMATE27'),
]

MOVIES = ['cutscenes/bath36.ogv', 'cutscenes/share61.ogv']

def signature():
    key = hashlib.sha256(Path(__file__).read_bytes())
    for file in [DEV/'LastLight.pck', DEV/'LastLight.exe', *(DEV/name for name in MOVIES)]:
        if file.exists():
            with file.open('rb') as stream:
                for block in iter(lambda: stream.read(1024*1024), b''):
                    key.update(block)
    return key.hexdigest()

def check(case, work, logdir):
    label, name, flags, marker = case
    profile = work / name
    profile.mkdir()
    log = logdir / (name + '.log')
    args = [str(work/'LastLight.exe'), '--headless', '--fixed-fps', '60', '--audio-driver', 'Dummy',
            '--log-file', str(log), '--quit-after', '7000', '--', '--map-check', *flags.split()]
    try:
        result = subprocess.run(args, cwd=work, env=dict(os.environ, APPDATA=str(profile)),
                                capture_output=True, timeout=240,
                                creationflags=getattr(subprocess,'CREATE_NO_WINDOW',0))
    except subprocess.TimeoutExpired:
        return label,name,False,'timeout'
    raw = log.read_text(encoding='utf-8', errors='replace') if log.exists() else ''
    console = (result.stdout+result.stderr).decode('utf-8','replace')
    failure = re.search(r'(?m)^(?:SCRIPT ERROR|ERROR:|CHECK\S* .* false\b).*',raw+'\n'+console)
    expected = marker + (r' \d+' if marker=='SAMPLES' else '') + r' [Ee][Rr][Rr][Oo][Rr][Ss] 0'
    ok = result.returncode==0 and not failure and re.search('(?m)^'+expected+r'\s*$',raw) is not None
    if not ok:
        (logdir/(name+'.console.txt')).write_text(console,encoding='utf8')
    detail = failure[0] if failure else (raw.strip().splitlines() or ['No result'])[ -1]
    return label,name,ok,detail[:190]

def run(changed):
    OUT.mkdir(parents=True,exist_ok=True)
    stamp = OUT/'passed.txt'
    sig = signature()
    if changed and stamp.exists() and stamp.read_text().strip()==sig:
        print('Unchanged build already checked.')
        return 0
    cases = QUICK if changed else FULL
    name = 'quick' if changed else 'full'
    logs = Path(tempfile.mkdtemp(prefix=name+'-',dir=OUT))
    results=[]
    with tempfile.TemporaryDirectory(dir=OUT) as temp:
        work=Path(temp)
        for file in ['LastLight.exe','LastLight.pck']:
            shutil.copyfile(DEV/file,work/file)
        (work/'cutscenes').mkdir()
        for movie in MOVIES:
            if (DEV/movie).exists():
                shutil.copyfile(DEV/movie,work/movie)
        with ThreadPoolExecutor(max_workers=1 if changed else 2) as jobs:
            for entry in jobs.map(lambda item: check(item,work,logs),cases):
                results.append(entry)
                print('PASS' if entry[2] else 'FAIL', entry[1],entry[3],flush=True)
    passed=sum(int(row[2]) for row in results)
    report=[f'# 开发包回归检查　{passed} / {len(results)}', '',
            time.strftime('%Y-%m-%d %H:%M:%S') + '　' + ('快速检查' if changed else '完整检查'),
            '',f'构建标识 `{sig[:16]}`','', '| 检查 | 结果 | 日志末行或首条错误 |','|---|---|---|']
    for label,key,ok,detail in results:
        report.append(f'| [{label}]({logs.name}/{key}.log) | {"通过" if ok else "失败"} | {detail} |')
    (OUT/(name+'.md')).write_text('\n'.join(report)+'\n', encoding='utf-8')
    if passed!=len(cases):return 1
    stamp.write_text(sig)
    print('CHECK OK')
    return 0

if __name__=='__main__':
    parser=argparse.ArgumentParser()
    parser.add_argument('--changed',action='store_true')
    sys.exit(run(parser.parse_args().changed))

