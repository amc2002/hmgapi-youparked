"""Make YouParked's four launcher tile pictures from the upstream app icon.

    python make_icons.py <icon png> <out dir>

<icon png> is upstream's 99x99 package icon (git show f7eb302:gen5w-youtube-app/pkg/icon.png). Day and night are copies of
it; the two "disabled" pictures are a grey version at 40% opacity, like the stock greyed-out tiles.
Prints each file written and a done line. Needs Pillow (run without -I: it is in the user site).
"""
import sys
from pathlib import Path
from PIL import Image


def main(argv):
    if len(argv) != 3:
        sys.stderr.write("usage: make_icons.py <icon png> <out dir>\n")
        return 2
    src, out = Path(argv[1]), Path(argv[2])
    out.mkdir(parents=True, exist_ok=True)
    icon = Image.open(src).convert("RGBA")
    for name in ("icon.png", "icon_night.png"):
        icon.save(out / name)
        print("wrote", out / name)
    r, g, b, a = icon.split()
    grey = Image.merge("LA", (icon.convert("L"), a.point(lambda v: v * 40 // 100))).convert("RGBA")
    for name in ("icon_disabled.png", "icon_disabled_night.png"):
        grey.save(out / name)
        print("wrote", out / name)
    print("done:", out)
    return 0


if __name__ == "__main__":
    sys.exit(main(sys.argv))
