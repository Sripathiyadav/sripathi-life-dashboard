"""Draws the pattern behind the pages as an SVG: python3 tool/pattern.py > pattern.svg

A flower in the middle, and eight arms that swirl out of it. Every arm brings
its petals, spiral, leaves and tendrils, and is turned around the middle.
A browser turns the SVG into assets/images/pattern.jpg, 1800 px wide.
"""

import cmath
import math

ARMS = 8
LINE = "#6d001a"  # the burgundy of the app
BLACK = "#000"


def path(points, close=False):
    """A smooth line through the points (complex numbers)."""
    d = f"M{points[0].real:.1f} {points[0].imag:.1f}"
    last = len(points) - 1
    for i in range(last):
        before, a, b, after = (
            points[max(i - 1, 0)],
            points[i],
            points[i + 1],
            points[min(i + 2, last)],
        )
        c1, c2 = a + (b - before) / 6, b - (after - a) / 6
        d += "C" + " ".join(f"{p.real:.1f} {p.imag:.1f}" for p in (c1, c2, b))
    return d + ("Z" if close else "")


def line(points, width=3.0):
    return (
        f'<path d="{path(points)}" fill="none" stroke="{LINE}" '
        f'stroke-width="{width:.1f}" stroke-linecap="round"/>'
    )


def area(points, fill=BLACK, width=3.4):
    return (
        f'<path d="{path(points, True)}" fill="{fill}" stroke="{LINE}" '
        f'stroke-width="{width}" stroke-linejoin="round"/>'
    )


def dot(at, radius, fill=BLACK):
    return f'<circle cx="{at.real:.1f}" cy="{at.imag:.1f}" r="{radius:.1f}" fill="{fill}"/>'


def steps(count):
    return [i / count for i in range(count + 1)]


def swirl(r0, r1, a0, a1, count=24):
    """A line from radius r0 to r1 that turns from angle a0 to a1 (degrees)."""
    return [
        cmath.rect(r0 + (r1 - r0) * t, math.radians(a0 + (a1 - a0) * t**0.85))
        for t in steps(count)
    ]


def sides(middle, width):
    """The two edges of a band around a line. width(t) is half its width."""
    left, right = [], []
    for i, p in enumerate(middle):
        way = middle[min(i + 1, len(middle) - 1)] - middle[max(i - 1, 0)]
        out = way / abs(way) * 1j * width(i / (len(middle) - 1))
        left.append(p + out)
        right.append(p - out)
    return left, right


def curved(base, angle, length, bend, count=24):
    """A line that starts at base and bends evenly by bend degrees."""
    points, step = [base], length / count
    for t in steps(count)[:-1]:
        points.append(points[-1] + cmath.rect(step, math.radians(angle + bend * t)))
    return points


def leaf(base, angle, length, wide, bend=35, veins=11):
    """A leaf with a middle line, curved veins and a row of small dots."""
    middle = curved(base, angle, length, bend, 40)
    left, right = sides(middle, lambda t: wide * math.sin(math.pi * t**0.72) ** 0.9)
    out = [area(left + right[::-1]), line(middle, 3)]
    for i in range(1, veins + 1):
        k = round(40 * (0.08 + 0.78 * i / (veins + 1)))
        ahead = min(40, k + 5)
        for side in (left, right):
            tip = middle[k] + (side[ahead] - middle[k]) * 0.94
            bow = (middle[k] + tip) / 2 + (middle[ahead] - middle[k]) * 0.16
            out.append(line([middle[k], bow, tip], 2.6))
    for i in range(4):
        k = 9 + i * 3
        out.append(dot((middle[k] + left[k]) / 2, 2.4, LINE))
    return out


def striped(base, angle, length, wide, bend, stripes=7):
    """A petal filled with lines that meet at its tip."""
    middle = curved(base, angle, length, bend)
    shape = lambda t: wide * math.sin(math.pi * (0.16 + 0.84 * t)) ** 0.8
    left, right = sides(middle, shape)
    out = [area(left + right[::-1])]
    for i in range(1, stripes):
        part = i / stripes
        out.append(
            line([a + (b - a) * part for a, b in zip(left, right)][1:-1], 2.3)
        )
    return out


def scroll():
    """The thick band with dots of an arm, which rolls up into a spiral."""
    middle = swirl(70, 400, -34, 40, 40)
    way, radius = cmath.phase(middle[-1] - middle[-2]), 62
    center = middle[-1] + cmath.rect(radius, way + math.pi / 2)
    start = way - math.pi / 2
    middle += [
        center + cmath.rect(radius * (1 - 0.6 * t), start + math.tau * 1.1 * t)
        for t in steps(44)[1:]
    ]
    left, right = sides(middle, lambda t: 18 * (1 - t) ** 0.8 + 3)
    shape = left + right[::-1]
    # First a wide black one, so that the band stands clear of the rest.
    back = area(shape, BLACK, 22).replace(f'stroke="{LINE}"', f'stroke="{BLACK}"')
    out = [dot(center, radius), back]
    out.append(area(shape, LINE, 1))
    out += [dot(middle[k], 5.6 - k * 0.055) for k in range(9, 72, 4)]
    return out + [dot(center, 17, LINE), dot(center, 9)]


def leaves():
    """The tendrils and leaves of an arm, which lie at the back."""
    out = []
    # Long tendrils, in pairs, that reach the edge of the picture.
    for start, turn, wide in ((2, 58, 10), (14, 66, 9), (25, 44, 8), (36, 52, 7)):
        middle = swirl(360, 1000, start, start + turn, 40)
        left, right = sides(middle, lambda t: wide * (1 - t) * min(1, t * 5) + 0.3)
        out.append(area(left + right[::-1], BLACK, 3.2))
    # Leaves, the far ones first.
    out += leaf(cmath.rect(640, math.radians(46)), 60, 320, 56, 40, 14)
    out += leaf(cmath.rect(630, math.radians(24)), 2, 260, 42, 45, 12)
    out += leaf(cmath.rect(500, math.radians(36)), 26, 300, 58, 45, 14)
    out += leaf(cmath.rect(455, math.radians(17)), -10, 235, 41, 50, 11)
    # Waves that fill the room between the spiral and the leaves.
    for i in range(9):
        out.append(
            line(swirl(285 + i * 15, 560 - i * 15, 12 + i * 3, 31 + i * 3.4), 2.8)
        )
    return out


def petals():
    """The striped petals of an arm, and a thin line with a bead."""
    out = []
    out += striped(cmath.rect(130, math.radians(16)), 26, 330, 66, 44, 13)
    out += striped(cmath.rect(150, math.radians(-10)), 16, 215, 38, 46, 8)
    bead = swirl(215, 455, -6, 40)
    out.append(line(bead, 3.4))
    out += [dot(bead[13], 15, LINE), dot(bead[13], 10.5), dot(bead[13], 5, LINE)]
    return out


def flower():
    out = []
    for i in range(ARMS):
        turn = cmath.rect(1, math.tau * i / ARMS)
        petal = curved(cmath.rect(26, 0), 0, 128, 46)
        left, right = sides(petal, lambda t: 29 * math.sin(math.pi * (0.1 + 0.88 * t)))
        for k in range(1, 5):
            rib = swirl(30, 150, 18 + k * 4, 34 + k * 6)
            out.append(line([p * turn for p in rib], 2.6))
        out.append(area([p * turn for p in left + right[::-1]], BLACK, 4))
        out += [dot(petal[k] * turn, 2.5 + k * 0.16, LINE) for k in (6, 11, 16, 20)]
    return out + [dot(0, 31, LINE)]


def main():
    layers = ""
    for layer in (leaves, petals, scroll):
        one = "".join(layer())
        for i in range(ARMS):
            layers += f'<g transform="rotate({360 * i / ARMS:g})">{one}</g>'
    print(
        '<svg xmlns="http://www.w3.org/2000/svg" viewBox="-900 -900 1800 1800">'
        f'<defs><g id="m">{layers}{"".join(flower())}</g>'
        '<radialGradient id="shade"><stop offset=".45" stop-opacity="0"/>'
        '<stop offset="1" stop-opacity=".6"/></radialGradient></defs>'
        '<rect x="-900" y="-900" width="1800" height="1800"/>'
        # The same pattern again, large and dim, fills the corners.
        '<use href="#m" transform="rotate(21) scale(1.7)" opacity=".42"/>'
        '<use href="#m" transform="scale(1.06)"/>'
        '<rect x="-900" y="-900" width="1800" height="1800" fill="url(#shade)"/></svg>'
    )


main()
