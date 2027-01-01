"""Refresh the static atlas from the current game without loading player saves."""
from pathlib import Path
import os, sys, shutil, subprocess

here=Path(__file__).resolve().parent
root=here.parents[1]
cache=root/'Study/Ep48'
cache.mkdir(parents=True,exist_ok=True)
profile=cache/'Profile'
profile.mkdir(exist_ok=True)
env=dict(os.environ,APPDATA=str(profile))
options={'cwd':root,'env':env,'check':True,'creationflags':getattr(subprocess,'CREATE_NO_WINDOW',0)}

def pack():
    subprocess.run([sys.executable,'-X','utf8',here.parent/'testpack.py'],**options)

def survey():
    log=cache/'survey.log'
    result=subprocess.run([root/'CityTest/LastLight.exe','--headless','--fixed-fps','60','--audio-driver','Dummy',
                           '--log-file',log,'--quit-after','600','--','--map-check','--bake48'],
                          capture_output=True,timeout=240,**options)
    report=log.read_text('utf8',errors='replace')
    if 'ATLAS48 vertices ' not in report or 'ERROR:' in report:
        raise RuntimeError('Survey failed. See '+str(log))
    print(report.strip().splitlines()[-1],flush=True)

if __name__=='__main__':
    if not shutil.which('g++'):sys.exit('Install g++ or add it to PATH.')
    candidates=[os.environ.get('ATLAS_PYTHON'),sys.executable,'J:/ComfyUI/venv/Scripts/python.exe']
    py=next((p for p in candidates if p and Path(p).is_file() and
             subprocess.run([p,'-c','import cv2,numpy'],capture_output=True).returncode==0),None)
    if not py:sys.exit('Set ATLAS_PYTHON to a Python executable with numpy and opencv-python.')
    pack()
    survey()
    subprocess.run([py,'-X','utf8',here/'build.py'],**options)
    pack()
    # Only remove scratch buffers explicitly created by this bake.
    if '--keep-depth' not in sys.argv:
        import json
        manifest=json.loads((root/'City012/atlas48.citydata').read_text('utf8'))
        for i in range(len(manifest)):(cache/f'sheet{i}.raw').unlink(missing_ok=True)
        (cache/'scene.bin').unlink(missing_ok=True)
    print('Atlas ready in CityTest.')

