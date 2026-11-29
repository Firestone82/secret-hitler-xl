"""Packs the STLs and 3MF projects into download bundles for the website, in models/dist/:
one per board frame (2- and 3-piece sets), one for the placards and the token, one for each style of
the draw and discard piles, and one with everything.
The site build copies them to 3d/ (angular.json), and the deploy workflow runs this script first.
Run after export.sh and make_3mf.py:
    python3 models/pack.py
Needs only the Python standard library.
"""
import zipfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
STL, MF, OUT = HERE / 'stl', HERE / '3mf', HERE / 'dist'
PREFIX = 'secret-hitler-xl-3d'


def board_files(board: str) -> list[tuple[Path, str]]:
    files = []
    for n in (2, 3):
        folder = f'{board}-frame/{n}-pieces'
        files.append((MF / f'board-{board}-{n}pc.3mf', f'{folder}/board-{board}-{n}pc.3mf'))
        files += [(p, f'{folder}/stl/{p.name}') for p in sorted(STL.glob(f'board-{board}-{n}pc-*.stl'))]
    return files


def small_files() -> list[tuple[Path, str]]:
    folder = 'placards-and-token'
    files = [(MF / 'placards-and-token.3mf', f'{folder}/placards-and-token.3mf')]
    files += [(p, f'{folder}/stl/{p.name}') for p in sorted(STL.glob('placard-*.stl'))]
    files.append((STL / 'election-tracker-token.stl', f'{folder}/stl/election-tracker-token.stl'))
    return files


def pile_files(style: str) -> list[tuple[Path, str]]:
    folder = f'piles-{style}'
    files = [(MF / f'piles-{style}.3mf', f'{folder}/piles-{style}.3mf')]
    files += [(p, f'{folder}/stl/{p.name}') for p in sorted(STL.glob(f'pile-*-{style}*.stl'))]
    return files


def pack(name: str, files: list[tuple[Path, str]]) -> None:
    out = OUT / f'{PREFIX}-{name}.zip'
    with zipfile.ZipFile(out, 'w', zipfile.ZIP_DEFLATED, compresslevel=9) as z:
        z.write(HERE / 'README.md', 'README.md')
        for src, arc in files:
            if not src.exists():
                raise SystemExit(f'missing {src.relative_to(HERE.parent)}: run export.sh and make_3mf.py first')
            z.write(src, arc)
    print(f'{out.relative_to(HERE.parent)}  {out.stat().st_size / 1e6:.1f} MB')


def main() -> None:
    OUT.mkdir(exist_ok=True)
    for old in OUT.glob('*.zip'):
        old.unlink()
    everything = []
    for board in ('liberal', 'fascist', 'communist'):
        files = board_files(board)
        pack(f'{board}-frame', files)
        everything += files
    pack('placards-and-token', small_files())
    piles = []
    for style in ('printed', 'slide-in'):
        pack(f'piles-{style}', pile_files(style))
        piles += pile_files(style)
    pack('all', everything + small_files() + piles)


if __name__ == '__main__':
    main()
