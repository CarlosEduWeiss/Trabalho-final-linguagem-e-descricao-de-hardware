#!/usr/bin/env python3
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "tools"))
from PIL import Image
import mips_s_sim as S
import mars2init as m2i

ppm, prog_txt, data_txt = sys.argv[1:4]
press = int(sys.argv[4]) if len(sys.argv) > 4 else 0
im = Image.open(ppm).convert("RGB")
grid = [im.getpixel((96 + 7 * x + 3, 16 + 7 * y + 3)) for y in range(64) for x in range(64)]
prog = [m2i.patch_instruction(w)[0] for _, w, _ in m2i.parse_text_dump(prog_txt, S.TEXT_BASE)]
keys = (lambda f: S.KEY_B if press and press <= f < press + 2 else 0)
cpu = S.MipsS(prog, m2i.parse_data_dump(data_txt, S.DATA_BASE), keys)
while cpu.cycles < (press + 12) * S.CYCLES_PER_FRAME:
    cpu.step()
best = min((sum(a != b for a, b in zip(grid, [S.rgb(c) for c in fb])), k)
           for k, (t, fb) in enumerate(cpu.frames_shown))
print(f"pixels diferentes do simulador: {best[0]} de 4096 (tela {best[1]} do simulador)")
im.save(os.path.splitext(ppm)[0] + ".png")
sys.exit(0 if best[0] == 0 else 1)
