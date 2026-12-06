"""Export the Windows build of SOUNDSCAPE with ffmpeg + ffprobe bundled, so a download runs with
nothing else installed. Windows only: it is the one platform whose native DSP library (bin/) is
built and verified; Linux/macOS would fall back to Godot's decoders, which is not the product.

    python export_release.py "<output folder>"

Reads build/ffmpeg/windows/{ffmpeg.exe,ffprobe.exe,LICENSE} (untracked), from
https://www.gyan.dev/ffmpeg/builds/ (release essentials). They land in <exe dir>/ffmpeg/, where
AudioEngine.tool_path() looks.
"""
import os, subprocess, sys, zipfile

HERE = os.path.dirname(os.path.abspath(__file__))
FF = os.path.join(HERE, 'build', 'ffmpeg', 'windows')
GODOT = os.environ.get('GODOT', r'C:\Users\Gavin\Documents\Apps\Godot\Godot_v4.7.2-stable_win64_console.exe')
FILES = ['ffmpeg.exe', 'ffprobe.exe', 'LICENSE']
DLL = 'libsoundscape_dsp.windows.template_release.x86_64.dll'


def main(out):
    missing = [f for f in FILES if not os.path.exists(os.path.join(FF, f))]
    if missing:
        sys.exit(f'missing in {FF}: {missing} (see the docstring for where to get them)')
    os.makedirs(out, exist_ok=True)
    path = os.path.join(out, 'SOUNDSCAPE BETA v1.6 WIN.zip')
    if os.path.exists(path):
        os.remove(path)
    print('exporting ->', path, flush=True)
    r = subprocess.run([GODOT, '--headless', '--path', HERE, '--export-release', 'Windows Desktop', path],
                       capture_output=True, text=True, errors='replace')
    if r.returncode != 0 or not os.path.exists(path):
        sys.exit(f'export failed:\n{r.stdout[-2000:]}\n{r.stderr[-2000:]}')
    with zipfile.ZipFile(path, 'a', zipfile.ZIP_DEFLATED) as z:
        for f in FILES:
            z.write(os.path.join(FF, f), f'ffmpeg/{f}')
    names = zipfile.ZipFile(path).namelist()
    lost = [w for w in [DLL] + [f'ffmpeg/{f}' for f in FILES] if w not in names]
    assert not lost, f'not in the zip: {lost}'   # no DLL = Godot fallback decoders, never ship that
    print('  ok,', round(os.path.getsize(path) / 1e6), 'MB', flush=True)


if __name__ == '__main__':
    main(sys.argv[1] if len(sys.argv) > 1 else os.path.join(HERE, '..', 'SOUNDSCAPE RELEASES', 'HEADLESS HORSEMAN', 'v1.6', 'export'))
