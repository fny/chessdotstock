"""Makes the icon files of the app from `app_icon.svg`, and the picture of the welcome screen from
`welcome_hero.svg`. Needs Pillow and Google Chrome."""

import json
import pathlib
import subprocess
import tempfile

from PIL import Image

S = 2048
CHROME = '/Applications/Google Chrome.app/Contents/MacOS/Google Chrome'
root = pathlib.Path(__file__).parent.parent
icons = root / 'ios/Runner/Assets.xcassets/AppIcon.appiconset'


def render(name: str) -> Image.Image:
    """The picture of the SVG file `name` of this folder, S pixels wide and high."""
    with tempfile.TemporaryDirectory() as folder:
        page = pathlib.Path(folder) / 'icon.html'
        picture = pathlib.Path(folder) / 'icon.png'
        svg = (root / 'scripts' / name).read_text()
        page.write_text(f'<body style="margin:0"><div style="width:{S}px;height:{S}px">{svg}</div>')
        subprocess.run(
            [
                CHROME,
                '--headless',
                '--disable-gpu',
                '--hide-scrollbars',
                '--force-device-scale-factor=1',
                f'--window-size={S},{S}',
                f'--screenshot={picture}',
                page.as_uri(),
            ],
            check=True,
            capture_output=True,
        )
        image = Image.open(picture).convert('RGB')
    assert image.size == (S, S), image.size
    return image


icon = render('app_icon.svg')
for entry in json.loads((icons / 'Contents.json').read_text())['images']:
    pixels = round(float(entry['size'].split('x')[0]) * int(entry['scale'][0]))
    icon.resize((pixels, pixels), Image.LANCZOS).save(icons / entry['filename'])
render('welcome_hero.svg').resize((1024, 1024), Image.LANCZOS).save(
    root / 'assets/images/chessdotstock_hero.png'
)
