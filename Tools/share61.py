"""Build the optional EP03 sharing scene from the local, subtitled episode."""
from pathlib import Path
import argparse
import shutil
import subprocess

def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path)
    parser.add_argument("--ffmpeg", default=shutil.which("ffmpeg"))
    args = parser.parse_args()
    ffmpeg = args.ffmpeg or next(Path("F:/GameDev/Tools/FFmpeg").glob("*/bin/ffmpeg.exe"), None)
    if not ffmpeg or not args.source.is_file():
        parser.error("Specify the episode 03 source and a working FFmpeg executable.")
    folder = Path(__file__).resolve().parents[1] / "CityTest" / "cutscenes"
    folder.mkdir(exist_ok=True, parents=True)
    target = folder / "share61.ogv"
    tmp = target.with_suffix(".build.ogv")
    # Start at the two-shot, leave on the wide shot before the dissolve to the stairs.
    subprocess.run([ffmpeg, "-v", "error", "-y", "-ss", "1231.855625", "-i", args.source,
                    "-t", "42", "-map", "0:v:0", "-map", "0:a:0", "-map_metadata", "-1",
                    "-c:v", "libtheora", "-q:v", "9", "-pix_fmt", "yuv420p",
                    "-vf", "fade=t=in:d=0.16,fade=t=out:st=41.56:d=0.4",
                    "-c:a", "libvorbis", "-q:a", "5",
                    "-af", "afade=t=in:d=0.1,afade=t=out:st=41.38:d=0.6", tmp], check=True)
    tmp.replace(target)
    print(target)

if __name__ == "__main__":
    main()
