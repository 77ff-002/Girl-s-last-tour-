"""Build the optional external Godot movie from the local episode 02 master."""
import argparse
from pathlib import Path
import shutil
import subprocess

def main():
    ap = argparse.ArgumentParser(description=__doc__)
    ap.add_argument('source', type=Path, help='Local MP4 with the same timings as the reference episode')
    ap.add_argument('--ffmpeg', default=shutil.which('ffmpeg'))
    args = ap.parse_args()
    ffmpeg = args.ffmpeg or next(Path('F:/GameDev/Tools/FFmpeg').glob('*/bin/ffmpeg.exe'), None)
    if not ffmpeg or not args.source.is_file():
        ap.error('Specify the local episode and a working FFmpeg executable.')
    folder = Path(__file__).resolve().parents[1] / 'CityTest' / 'cutscenes'
    folder.mkdir(exist_ok=True, parents=True)
    target = folder / 'bath36.ogv'
    tmp = folder / 'bath36.build.ogv'
    subprocess.run([ffmpeg, '-loglevel', 'error', '-y', '-ss', '389.263875', '-i', args.source,
                    '-t', '105.72', '-map', '0:v:0', '-map', '0:a:0', '-map_metadata', '-1',
                    '-c:v', 'libtheora', '-q:v', '8', '-pix_fmt', 'yuv420p',
                    '-c:a', 'libvorbis', '-q:a', '5', '-af',
                    'afade=t=in:d=0.12,afade=t=out:st=105.28:d=0.42', tmp], check=True)
    tmp.replace(target)
    print(target)

if __name__ == '__main__':
    main()
