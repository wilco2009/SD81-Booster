#!/usr/bin/env python3
"""Genera icons.inc: los 4 iconos de las pestanas de BTCONFIG (raton, teclado, mando, joystick).

Cada icono mide 32x24 pixeles (4x3 celdas). Se guarda celda-fila a celda-fila: para cada una de las 3 filas de celdas,
sus 8 lineas de pixeles y, en cada linea, los 4 bytes. 96 bytes por icono, en el orden de las pestanas.
Ejecutar:  python gen_icons.py   (escribe icons.inc y ensena los iconos en ASCII)
"""
W, H = 32, 24


class Canvas:
    def __init__(self):
        self.p = [[0] * W for _ in range(H)]

    def px(self, x, y, v=1):
        if 0 <= x < W and 0 <= y < H:
            self.p[y][x] = v

    def hline(self, x0, x1, y, v=1):
        for x in range(x0, x1 + 1):
            self.px(x, y, v)

    def vline(self, x, y0, y1, v=1):
        for y in range(y0, y1 + 1):
            self.px(x, y, v)

    def rect(self, x0, y0, x1, y1, v=1):
        self.hline(x0, x1, y0, v); self.hline(x0, x1, y1, v)
        self.vline(x0, y0, y1, v); self.vline(x1, y0, y1, v)

    def fill(self, x0, y0, x1, y1, v=1):
        for y in range(y0, y1 + 1):
            self.hline(x0, x1, y, v)

    def disc(self, cx, cy, r):
        for y in range(cy - r, cy + r + 1):
            for x in range(cx - r, cx + r + 1):
                if (x - cx) ** 2 + (y - cy) ** 2 <= r * r + r:
                    self.px(x, y)

    def ring(self, cx, cy, r):
        for y in range(cy - r - 1, cy + r + 2):
            for x in range(cx - r - 1, cx + r + 2):
                d = (x - cx) ** 2 + (y - cy) ** 2
                if r * r - r <= d <= r * r + r:
                    self.px(x, y)


def rounded(c, x0, y0, x1, y1):
    """Contorno con esquinas cortadas a 45 grados (2 pixeles)."""
    c.hline(x0 + 2, x1 - 2, y0); c.hline(x0 + 2, x1 - 2, y1)
    c.vline(x0, y0 + 2, y1 - 2); c.vline(x1, y0 + 2, y1 - 2)
    c.px(x0 + 1, y0 + 1); c.px(x1 - 1, y0 + 1); c.px(x0 + 1, y1 - 1); c.px(x1 - 1, y1 - 1)


def mouse():
    c = Canvas()
    # cable
    c.vline(16, 0, 1); c.px(17, 0); c.px(18, 0)
    # cuerpo
    rounded(c, 10, 2, 22, 21)
    c.px(11, 20); c.px(21, 20); c.px(11, 3); c.px(21, 3)
    c.hline(11, 21, 9)          # linea de los botones
    c.vline(16, 2, 9)           # separacion entre botones
    c.fill(13, 5, 14, 7)        # rueda/boton izquierdo marcado
    c.fill(18, 5, 19, 7)
    return c


def keyboard():
    c = Canvas()
    rounded(c, 0, 4, 31, 20)
    # tres filas de teclas de 2x2 cada 3 pixeles
    for row, (y, x0) in enumerate(((7, 3), (11, 4), (15, 5))):
        x = x0
        while x + 1 <= 28:
            c.fill(x, y, x + 1, y + 1)
            x += 3
    c.fill(9, 18, 22, 18)       # barra espaciadora
    return c


def gamepad():
    # silueta rellena (cuerpo + dos asas redondas) y luego solo su borde
    m = Canvas()
    m.fill(4, 5, 27, 14)
    m.fill(3, 6, 28, 13)
    m.disc(7, 15, 5)
    m.disc(24, 15, 5)
    c = Canvas()
    for y in range(H):
        for x in range(W):
            if m.p[y][x] and any(not (0 <= x + dx < W and 0 <= y + dy < H) or not m.p[y + dy][x + dx]
                                 for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                c.px(x, y)
    # cruceta
    c.fill(6, 9, 11, 10)
    c.fill(8, 7, 9, 12)
    # cuatro botones
    c.fill(22, 7, 23, 8)
    c.fill(19, 9, 20, 10)
    c.fill(25, 9, 26, 10)
    c.fill(22, 11, 23, 12)
    # select / start
    c.hline(13, 14, 12); c.hline(17, 18, 12)
    return c


def joystick():
    c = Canvas()
    c.disc(15, 4, 4)            # bola
    c.fill(14, 8, 16, 16)       # palanca
    rounded(c, 5, 16, 26, 22)   # base
    c.fill(8, 13, 11, 15)       # boton de disparo
    c.hline(7, 12, 16, 1)
    return c


def to_bytes(c):
    out = []
    for cy in range(3):
        for line in range(8):
            y = cy * 8 + line
            for bx in range(4):
                v = 0
                for b in range(8):
                    if c.p[y][bx * 8 + b]:
                        v |= 0x80 >> b
                out.append(v)
    return out


def main():
    icons = [("ic_mouse", mouse()), ("ic_keyb", keyboard()), ("ic_pad", gamepad()), ("ic_joy", joystick())]
    lines = ["; icons.inc - generado por gen_icons.py (no editar a mano). 4 iconos de 32x24, 96 bytes cada uno, en el orden de las pestanas.",
             "icons:"]
    for name, c in icons:
        print(name)
        for row in c.p:
            print("".join("#" if v else "." for v in row))
        data = to_bytes(c)
        lines.append(f"{name}:")
        for i in range(0, len(data), 16):
            lines.append("            defb " + ",".join(f"{v:03d}" for v in data[i:i + 16]))
    with open("icons.inc", "w", newline="\n") as f:
        f.write("\n".join(lines) + "\n")
    print("icons.inc escrito")


if __name__ == "__main__":
    main()
