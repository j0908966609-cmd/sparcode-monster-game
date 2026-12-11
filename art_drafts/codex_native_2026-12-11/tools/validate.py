"""Check actual PNGs against source prompts; optionally reproduce every pixel."""
import argparse
import hashlib
import json
from pathlib import Path
import tempfile

from PIL import Image
from build import ROOT, GROUND, frame_spec, generate, load_items, digest_files
from pixel_core import PALETTE, rgba


def require(condition, detail):
    if not condition:
        raise ValueError(detail)


def edges_match(image, axis):
    w,h = image.size
    if axis == 'x':
        return image.crop((0,0,1,h)).tobytes() == image.crop((w-1,0,w,h)).tobytes()
    return image.crop((0,0,w,1)).tobytes() == image.crop((0,h-1,w,h)).tobytes()


def check_image(path, size, opaque=False):
    require(path.is_file(), f'Missing {path}')
    with Image.open(path) as raw:
        require(raw.format == 'PNG' and raw.size == size, f'{path.name}: size {raw.size}, expected {size}')
        image = raw.convert('RGBA')
    colors = set(image.get_flattened_data())
    allowed = {rgba(c) for c in PALETTE} | {(0,0,0,0)}
    require(len(colors) <= 32 and colors <= allowed, f'{path.name}: palette violation ({len(colors)} colours)')
    alphas = set(image.getchannel('A').get_flattened_data())
    require(alphas <= {0,255}, f'{path.name}: partial alpha')
    require(image.getbbox() is not None and 255 in alphas, f'{path.name}: blank image')
    if opaque:
        require(alphas == {255}, f'{path.name}: ground should be fully opaque')
    else:
        require(0 in alphas, f'{path.name}: missing transparent background')
    return image


def validate(root):
    items = load_items()
    expected = {a['filename'] for a in items}
    actual = {p.name for p in (root/'sprites').glob('*.png')}
    require(actual == expected, f'Sprite inventory missing={expected-actual}, unexpected={actual-expected}')
    require(json.loads((root/'palette.json').read_text()) == PALETTE, 'Palette metadata differs')
    seen = {}
    for a in items:
        name = Path(a['filename']).stem
        opaque = name in GROUND or name in {'road_dirt','river_v'}
        image = check_image(root/'sprites'/a['filename'], (a['width'],a['height']), opaque)
        signature = (image.size, hashlib.sha256(image.tobytes()).hexdigest())
        require(signature not in seen, f'{name}: duplicates {seen.get(signature)}')
        seen[signature] = name
        w,h,frames = frame_spec(a)
        frame_bytes = []
        feet = []
        for n in range(frames):
            frame = image.crop((n*w,0,(n+1)*w,h))
            box = frame.getbbox()
            require(box is not None, f'{name}: empty frame {n}')
            if not opaque:
                require(box[0] > 0 and box[1] > 0 and box[2] < w and box[3] < h,
                        f'{name}: frame {n} cropped at canvas edge: {box} in {w}x{h}')
            feet.append(box[3])
            frame_bytes.append(frame.tobytes())
        if frames > 1:
            require(len(set(frame_bytes)) == frames, f'{name}: duplicated animation/level frames')
            # Grounded walk cycles retain the baseline; hero last frame is prone.
            end = 5 if name.startswith('hero_') else frames
            if name.startswith(('hero_','npc_')):
                require(len(set(feet[:end])) == 1, f'{name}: feet baseline changes: {feet}')
        if name in GROUND:
            variants = [image] + [check_image(root/'variants'/f'{name}_v{n}.png',(32,32),True) for n in range(1,4)]
            require(len({im.tobytes() for im in variants}) == 4, f'{name}: ground variants duplicated')
            for tile in variants:
                require(edges_match(tile,'x') and edges_match(tile,'y'), f'{name}: seam within ground variant')
                require(tile.crop((0,0,1,32)).tobytes() == image.crop((0,0,1,32)).tobytes(), f'{name}: variants cannot join horizontally')
                require(tile.crop((0,0,32,1)).tobytes() == image.crop((0,0,32,1)).tobytes(), f'{name}: variants cannot join vertically')
            sheet = check_image(root/'sheets'/a['filename'],(128,32),True)
            for n,tile in enumerate(variants):
                require(sheet.crop((n*32,0,n*32+32,32)).tobytes() == tile.tobytes(), f'{name}: variant sheet mismatch')
        if name == 'road_dirt':
            require(edges_match(image,'x'), 'Horizontal road left/right seam')
        if name == 'river_v':
            require(edges_match(image,'y'), 'Vertical river top/bottom seam')
    for subdir,names in (
            ('variants',{f'{n}_v{v}.png' for n in GROUND for v in range(1,4)}),
            ('sheets',{f'{n}.png' for n in GROUND})):
        require({p.name for p in (root/subdir).glob('*.png')} == names, f'{subdir}: wrong inventory')
    require(digest_files(root) == json.loads((root/'sha256.json').read_text()), 'PNG checksums differ from recorded files')
    return len(items)


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--root', type=Path, default=ROOT)
    parser.add_argument('--reproduce', action='store_true')
    args = parser.parse_args()
    count = validate(args.root)
    if args.reproduce:
        with tempfile.TemporaryDirectory() as temp:
            output = Path(temp)
            generate(output)
            require(digest_files(args.root) == digest_files(output), 'Rebuilt PNG files differ')
    print(f'PASS: {count} sprites + 9 variants + 3 sheets; dimensions, shared palette, binary alpha, '
          'frame margins, unique poses, walking feet, seams, inventory and SHA256 verified.'
          + (' Pixel reproduction passed.' if args.reproduce else ''))
