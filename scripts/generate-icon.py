"""Generate assets/onx.ico from the ONX mark geometry."""

from pathlib import Path

from PIL import Image, ImageDraw, ImageFilter


ROOT = Path(__file__).resolve().parent.parent
OUTPUT = ROOT / "assets" / "onx.ico"
SCALE = 4
SIZE = 256 * SCALE


def scaled_box(left: float, top: float, right: float, bottom: float) -> tuple[int, ...]:
    return tuple(round(value * SCALE) for value in (left, top, right, bottom))


image = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
mask = Image.new("L", (SIZE, SIZE), 0)
ImageDraw.Draw(mask).rounded_rectangle(
    scaled_box(9, 9, 247, 247),
    radius=54 * SCALE,
    fill=255,
)

background = Image.new("RGBA", (SIZE, SIZE))
pixels = background.load()
for y in range(SIZE):
    blend = y / (SIZE - 1)
    for x in range(SIZE):
        horizontal = x / (SIZE - 1)
        pixels[x, y] = (
            round(7 + 13 * blend + 3 * horizontal),
            round(17 + 26 * blend + 6 * horizontal),
            round(29 + 38 * blend + 10 * horizontal),
            255,
        )
image.alpha_composite(
    Image.composite(background, Image.new("RGBA", (SIZE, SIZE)), mask)
)

glow = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
glow_draw = ImageDraw.Draw(glow)
for radius, alpha in ((420, 10), (340, 14), (260, 20), (190, 28), (120, 34)):
    glow_draw.ellipse(
        scaled_box(
            72 - radius / 4,
            44 - radius / 4,
            72 + radius,
            44 + radius,
        ),
        fill=(111, 181, 255, alpha),
    )
glow = glow.filter(ImageFilter.GaussianBlur(42 * SCALE))
image.alpha_composite(
    Image.composite(glow, Image.new("RGBA", (SIZE, SIZE)), mask)
)

outline = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
outline_draw = ImageDraw.Draw(outline)
outline_draw.rounded_rectangle(
    scaled_box(11, 11, 245, 245),
    radius=52 * SCALE,
    outline=(49, 89, 121, 255),
    width=3 * SCALE,
)
image.alpha_composite(outline)

mark_mask = Image.new("L", (SIZE, SIZE), 0)
mark_draw = ImageDraw.Draw(mark_mask)
points = [
    tuple(round(value * SCALE) for value in point)
    for point in ((74, 176), (74, 80), (182, 176), (182, 80))
]
mark_draw.line(points, fill=255, width=26 * SCALE, joint="curve")
for point in points:
    radius = 13 * SCALE
    mark_draw.ellipse(
        (point[0] - radius, point[1] - radius, point[0] + radius, point[1] + radius),
        fill=255,
    )

mark_gradient = Image.new("RGBA", (SIZE, SIZE))
mark_pixels = mark_gradient.load()
start = (232, 246, 255)
middle = (157, 207, 255)
end = (95, 158, 232)
for y in range(SIZE):
    for x in range(SIZE):
        position = min(1.0, max(0.0, ((x / SIZE) + (y / SIZE)) / 2))
        if position < 0.45:
            amount = position / 0.45
            color = tuple(
                round(a + (b - a) * amount) for a, b in zip(start, middle)
            )
        else:
            amount = (position - 0.45) / 0.55
            color = tuple(
                round(a + (b - a) * amount) for a, b in zip(middle, end)
            )
        mark_pixels[x, y] = (*color, 255)
image.alpha_composite(
    Image.composite(
        mark_gradient,
        Image.new("RGBA", (SIZE, SIZE)),
        mark_mask,
    )
)

highlight = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
highlight_draw = ImageDraw.Draw(highlight)
highlight_draw.line(
    [
        tuple(round(value * SCALE) for value in point)
        for point in ((84, 160), (84, 96))
    ],
    fill=(238, 249, 255, 184),
    width=6 * SCALE,
)
highlight_draw.ellipse(
    scaled_box(81, 93, 87, 99),
    fill=(238, 249, 255, 184),
)
image.alpha_composite(highlight)

OUTPUT.parent.mkdir(parents=True, exist_ok=True)
image.resize((256, 256), Image.Resampling.LANCZOS).save(
    OUTPUT,
    format="ICO",
    sizes=[
        (16, 16),
        (24, 24),
        (32, 32),
        (48, 48),
        (64, 64),
        (128, 128),
        (256, 256),
    ],
)
print(OUTPUT)
