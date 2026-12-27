"""Draws the icon of the app: a pawn in front of an evaluation graph, on a chessboard. Needs Pillow."""

import json
import pathlib

from PIL import Image, ImageChops, ImageDraw

S = 2048
root = pathlib.Path(__file__).parent.parent
icons = root / 'ios/Runner/Assets.xcassets/AppIcon.appiconset'

image = Image.new('RGB', (S, S), '#26221f')
draw = ImageDraw.Draw(image)
cell = S // 4
for row in range(4):
    for col in range(4):
        if (row + col) % 2:
            draw.rectangle(
                (col * cell, row * cell, (col + 1) * cell - 1, (row + 1) * cell - 1), fill='#312c28'
            )

# The dip in the middle is behind the collar of the pawn.
points = [(-60, 1240), (330, 1150), (640, 1330), (940, 860), (1170, 930), (1560, 520), (2110, 400)]
area = Image.new('L', (S, S), 0)
ImageDraw.Draw(area).polygon([*points, (S + 60, S + 60), (-60, S + 60)], fill=75)
image.paste(Image.new('RGB', (S, S), '#81b64c'), mask=area)
draw.line(points, fill='#b2e068', width=96, joint='curve')
for x, y in points[1:-1]:
    draw.ellipse((x - 48, y - 48, x + 48, y + 48), fill='#b2e068')


def curve(start, control1, control2, end, steps=60):
    """The points of a cubic Bezier curve."""
    for step in range(steps + 1):
        t = step / steps
        weights = ((1 - t) ** 3, 3 * t * (1 - t) ** 2, 3 * t**2 * (1 - t), t**3)
        yield tuple(
            sum(w * p[axis] for w, p in zip(weights, (start, control1, control2, end)))
            for axis in (0, 1)
        )


def mirrored(points):
    """A shape that is symmetric around the center, from the points of its right side, top to bottom."""
    points = list(points)
    return [(C + x, y) for x, y in points] + [(C - x, y) for x, y in reversed(points)]


def mask(paint):
    result = Image.new('L', (S, S), 0)
    paint(ImageDraw.Draw(result))
    return result


# The pawn: a round head, a sloped collar, and a body like a bell.
C = S // 2
HEAD = (C, 590, 250)
collar = mirrored([(130, 770), (300, 895), *curve((300, 895), (322, 915), (318, 985), (270, 1000))])
body = mirrored(
    [
        (138, 960),
        *curve((138, 1010), (150, 1160), (270, 1240), (370, 1325)),
        *curve((370, 1325), (450, 1395), (478, 1480), (478, 1570)),
        *curve((478, 1570), (440, 1650), (200, 1672), (0, 1672)),
    ]
)


def circle(x, y, radius):
    return (x - radius, y - radius, x + radius, y + radius)


head = mask(lambda d: d.ellipse(circle(*HEAD), fill=255))
collar = mask(lambda d: d.polygon(collar, fill=255))
body = mask(lambda d: d.polygon(body, fill=255))
pawn = ImageChops.lighter(ImageChops.lighter(head, collar), body)

LIGHT, SHADE = '#81b64c', '#5d9948'
# The light comes from the top left: each part is in the shade, but for its own lit side.
image.paste(SHADE, mask=pawn)
lit_body = mask(
    lambda d: d.polygon(
        [
            (0, 1075),
            *curve((C - 150, 1075), (C - 40, 1075), (C + 60, 1100), (C + 45, 1190)),
            *curve((C + 45, 1190), (C + 40, 1330), (C + 30, 1525), (C - 170, 1525)),
            (0, 1525),
        ],
        fill=255,
    )
)
image.paste(LIGHT, mask=ImageChops.multiply(body, lit_body))
image.paste(SHADE, mask=collar)
image.paste(LIGHT, mask=ImageChops.multiply(collar, ImageChops.offset(collar, -150, 0)))
image.paste(SHADE, mask=head)
x, y, radius = HEAD
lit_head = mask(lambda d: d.ellipse(circle(x - 62, y - 22, radius + 8), fill=255))
image.paste(LIGHT, mask=ImageChops.multiply(head, lit_head))
shine = Image.new('L', (S, S), 0)
ImageDraw.Draw(shine).ellipse((x - 92, y - 52, x + 92, y + 52), fill=255)
shine = ImageChops.offset(shine.rotate(42, Image.BICUBIC, center=(x, y)), -95, -105)
image.paste('#b2e068', mask=shine)

for entry in json.loads((icons / 'Contents.json').read_text())['images']:
    pixels = round(float(entry['size'].split('x')[0]) * int(entry['scale'][0]))
    image.resize((pixels, pixels), Image.LANCZOS).save(icons / entry['filename'])
# For the welcome screen: 96 points.
image.resize((288, 288), Image.LANCZOS).save(root / 'assets/images/chessdotstock.png')
