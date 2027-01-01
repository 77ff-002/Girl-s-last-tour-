from pathlib import Path
import struct as st, hashlib, sys

out = Path(__file__).resolve().parents[1]
src = out / 'City012'
b = (out / 'Tools/base.pck').read_bytes()
base, index = st.unpack_from('<QQ', b, 24)
n, = st.unpack_from('<I', b, index)
i = index + 4
files = {}

for _ in range(n):
    l, = st.unpack_from('<I', b, i)
    name = b[i + 4:i + 4 + l].rstrip(b'\0').decode()
    i += 4 + l
    start, size, digest, flags = st.unpack_from('<QQ16sI', b, i)
    i += 36
    data = b[base + start:base + start + size]
    if name.endswith('.gd.remap') and (src / name[:-6]).exists():
        files[name[:-6]] = ((src / name[:-6]).read_bytes(), 0)
        continue
    if name.endswith('.gdc') and (src / name[:-1]).exists():
        continue
    if name.endswith(('.gdshader', '.gdshaderinc', '.citybin', '.citydata')) and (src / name).exists():
        data = (src / name).read_bytes()
    files[name] = (data, flags)

# Auto-discover all source scripts, shaders, city binary/data assets, and memory photos under City012/
# (including clean subfolders like City012/story/ and City012/art/), skipping editor cache dirs.
PACK_EXTS = {'.gd', '.gdshader', '.gdshaderinc', '.citybin', '.citydata'}
SKIP_DIRS = {'.godot', '__pycache__'}
for p in sorted(src.rglob('*')):
    if not p.is_file():
        continue
    if any(part in SKIP_DIRS for part in p.relative_to(src).parts):
        continue
    rel = p.relative_to(src).as_posix()
    if p.suffix in PACK_EXTS or (rel.startswith('memories/') and p.suffix == '.jpg') or ((rel.startswith('voices/') or rel.startswith('bgm/')) and p.suffix in {'.wav', '.ogg', '.mp3'}):
        files[rel] = (p.read_bytes(), 0)
        # Drop stale compiled/remapped entries from base.pck if we have raw .gd source on disk.
        if p.suffix == '.gd':
            files.pop(rel + 'c', None)
            files.pop(rel + '.remap', None)

target = out / ('Study/Refactor40/CityTest' if '--audit40' in sys.argv else 'CityTest')
target.mkdir(parents=True, exist_ok=True)
with (target / 'LastLight.pck').open('wb') as f:
    f.write(b[:base])
    idx = bytearray(st.pack('<I', len(files)))
    for name, (data, flags) in sorted(files.items()):
        path = name.encode()
        path += bytes(-len(path) % 4)
        idx += st.pack('<I', len(path)) + path + st.pack('<QQ16sI', f.tell() - base, len(data), hashlib.md5(data).digest(), flags)
        f.write(data)
        f.write(bytes(-f.tell() % 16))
    offset = f.tell()
    f.write(idx)
    f.seek(32)
    f.write(st.pack('<Q', offset))
