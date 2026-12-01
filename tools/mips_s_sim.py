#!/usr/bin/env python3
import argparse
import os
import sys

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import mars2init as m2i

TEXT_BASE, DATA_BASE, DATA_SIZE = 0x00400000, 0x10010000, 0x2000
CTRL, KEYS, FB_BASE, FB_SIZE = 0xFFFF0000, 0xFFFF0004, 0xFFFF0008, 4096
FRAME_REG, RANDOM_REG = 0xFFFF1010, 0xFFFF1014

CPU_HZ = 50_000_000
CYCLES_PER_FRAME = 800 * 525 * 2
COPY_CYCLES = 4096 + 4

KEY_U, KEY_D, KEY_L, KEY_R, KEY_B = 1, 2, 4, 8, 16

PALETTE = {0: 0x000, 1: 0xE11, 2: 0xF80, 3: 0xEE0, 4: 0x0D0, 5: 0x4AF, 6: 0xE0E,
           7: 0xFFF, 8: 0x333}


def rgb(c):
    v = PALETTE.get(c, 0xF0F)
    return ((v >> 8) & 15) * 17, ((v >> 4) & 15) * 17, (v & 15) * 17


class SimError(Exception):
    pass


class MipsS:
    def __init__(self, prog, data_words, keys_fn):
        self.prog = prog
        self.ram = bytearray(DATA_SIZE)
        for addr, w in data_words.items():
            off = addr - DATA_BASE
            if 0 <= off < DATA_SIZE:
                self.ram[off:off + 4] = w.to_bytes(4, "little")
        self.back = bytearray(FB_SIZE)
        self.front = bytearray(FB_SIZE)
        self.r = [0] * 32
        self.hi = self.lo = 0
        self.pc = TEXT_BASE
        self.cycles = 0
        self.instrs = 0
        self.copy_done_at = 0
        self.rand_state = 0xACE1ACE1
        self.keys_fn = keys_fn
        self.frames_shown = []
        self.last_poll_pc = None
        self.mul_count = 0
        self.skipped = 0

    def frame_no(self):
        return self.cycles // CYCLES_PER_FRAME

    def load(self, addr, size):
        if DATA_BASE <= addr < DATA_BASE + DATA_SIZE:
            off = addr - DATA_BASE
            if size == 4:
                if addr & 3:
                    raise SimError(f"lw desalinhado em 0x{addr:08x}")
                return int.from_bytes(self.ram[off:off + 4], "little")
            return self.ram[off]
        if addr == FRAME_REG:
            return self.frame_no() & 0xFFFFFFFF
        if addr == CTRL:
            return 1 if self.cycles < self.copy_done_at else 0
        if addr == KEYS:
            return self.keys_fn(self.frame_no())
        if addr == RANDOM_REG:
            x = self.rand_state ^ (self.cycles & 0xFFFFFFFF)
            x ^= (x << 13) & 0xFFFFFFFF
            x ^= x >> 17
            x ^= (x << 5) & 0xFFFFFFFF
            self.rand_state = x
            return x
        raise SimError(f"leitura de endereco inexistente 0x{addr:08x} (pc=0x{self.pc:08x})")

    def store(self, addr, value, size):
        if DATA_BASE <= addr < DATA_BASE + DATA_SIZE:
            off = addr - DATA_BASE
            if size == 4:
                if addr & 3:
                    raise SimError(f"sw desalinhado em 0x{addr:08x}")
                self.ram[off:off + 4] = (value & 0xFFFFFFFF).to_bytes(4, "little")
            else:
                self.ram[off] = value & 0xFF
            return
        if FB_BASE <= addr < FB_BASE + FB_SIZE:
            if size != 1:
                raise SimError(f"sw no framebuffer (so sb e suportado) pc=0x{self.pc:08x}")
            self.back[addr - FB_BASE] = value & 0x0F
            return
        if addr == CTRL:
            self.front[:] = self.back
            if value & 1:
                self.back[:] = bytes(FB_SIZE)
            self.copy_done_at = self.cycles + COPY_CYCLES
            self.frames_shown.append((self.cycles, bytes(self.front)))
            return
        raise SimError(f"escrita em endereco inexistente 0x{addr:08x} (pc=0x{self.pc:08x})")

    def step(self):
        idx = (self.pc - TEXT_BASE) >> 2
        if not 0 <= idx < len(self.prog):
            raise SimError(f"PC fora da ROM: 0x{self.pc:08x}")
        w = self.prog[idx]
        name = m2i.mips_s_name(w)
        if name is None:
            raise SimError(f"instrucao fora do MIPS_S 0x{w:08x} em 0x{self.pc:08x}")
        r = self.r
        rs, rt, rd = (w >> 21) & 31, (w >> 16) & 31, (w >> 11) & 31
        sh = (w >> 6) & 31
        imm = w & 0xFFFF
        simm = imm - 0x10000 if imm & 0x8000 else imm
        npc = (self.pc + 4) & 0xFFFFFFFF
        nxt = npc
        cyc = 4
        M = 0xFFFFFFFF

        def s32(v):
            return v - (1 << 32) if v & 0x80000000 else v

        def wr(reg, v):
            if reg:
                r[reg] = v & M

        if name == "addu":
            wr(rd, r[rs] + r[rt])
        elif name == "subu":
            wr(rd, r[rs] - r[rt])
        elif name == "and":
            wr(rd, r[rs] & r[rt])
        elif name == "or":
            wr(rd, r[rs] | r[rt])
        elif name == "xor":
            wr(rd, r[rs] ^ r[rt])
        elif name == "nor":
            wr(rd, ~(r[rs] | r[rt]))
        elif name == "sll":
            wr(rd, r[rt] << sh)
        elif name == "srl":
            wr(rd, r[rt] >> sh)
        elif name == "sra":
            wr(rd, s32(r[rt]) >> sh)
        elif name == "sllv":
            wr(rd, r[rt] << (r[rs] & 31))
        elif name == "srlv":
            wr(rd, r[rt] >> (r[rs] & 31))
        elif name == "srav":
            wr(rd, s32(r[rt]) >> (r[rs] & 31))
        elif name == "slt":
            wr(rd, int(s32(r[rs]) < s32(r[rt])))
        elif name == "sltu":
            wr(rd, int(r[rs] < r[rt]))
        elif name == "addiu":
            wr(rt, r[rs] + simm)
        elif name == "andi":
            wr(rt, r[rs] & imm)
        elif name == "ori":
            wr(rt, r[rs] | imm)
        elif name == "xori":
            wr(rt, r[rs] ^ imm)
        elif name == "slti":
            wr(rt, int(s32(r[rs]) < simm))
        elif name == "sltiu":
            wr(rt, int(r[rs] < (simm & M)))
        elif name == "lui":
            wr(rt, imm << 16)
        elif name == "lw":
            addr = (r[rs] + simm) & M
            v = self.load(addr, 4)
            if addr in (FRAME_REG, CTRL) and self.last_poll_pc == self.pc:
                before = self.cycles
                if addr == FRAME_REG:
                    self.cycles = (self.frame_no() + 1) * CYCLES_PER_FRAME
                else:
                    self.cycles = max(self.cycles, self.copy_done_at)
                self.skipped += self.cycles - before
                v = self.load(addr, 4)
            self.last_poll_pc = self.pc if addr in (FRAME_REG, CTRL) else None
            wr(rt, v)
            cyc = 5
        elif name == "lbu":
            wr(rt, self.load((r[rs] + simm) & M, 1))
            cyc = 5
        elif name == "sw":
            self.store((r[rs] + simm) & M, r[rt], 4)
        elif name == "sb":
            self.store((r[rs] + simm) & M, r[rt], 1)
        elif name == "beq":
            if r[rs] == r[rt]:
                nxt = (npc + (simm << 2)) & M
        elif name == "bne":
            if r[rs] != r[rt]:
                nxt = (npc + (simm << 2)) & M
        elif name == "bgez":
            if s32(r[rs]) >= 0:
                nxt = (npc + (simm << 2)) & M
        elif name == "blez":
            if s32(r[rs]) <= 0:
                nxt = (npc + (simm << 2)) & M
        elif name == "j":
            nxt = (npc & 0xF0000000) | ((w & 0x3FFFFFF) << 2)
        elif name == "jal":
            r[31] = npc
            nxt = (npc & 0xF0000000) | ((w & 0x3FFFFFF) << 2)
        elif name == "jr":
            nxt = r[rs]
        elif name == "jalr":
            target = r[rs]
            wr(rd, npc)
            nxt = target
        elif name == "multu":
            p = r[rs] * r[rt]
            self.hi, self.lo = (p >> 32) & M, p & M
            cyc = 67
            self.mul_count += 1
        elif name == "divu":
            if r[rt] == 0:
                raise SimError(f"divisao por zero em 0x{self.pc:08x}")
            self.lo, self.hi = r[rs] // r[rt], r[rs] % r[rt]
            cyc = 67
            self.mul_count += 1
        elif name == "mfhi":
            wr(rd, self.hi)
        elif name == "mflo":
            wr(rd, self.lo)
        else:
            raise SimError(f"nao implementado: {name}")
        self.pc = nxt
        self.cycles += cyc
        self.instrs += 1


def save_png(fb, path, scale=6):
    from PIL import Image
    im = Image.new("RGB", (64, 64))
    im.putdata([rgb(c) for c in fb])
    im.resize((64 * scale, 64 * scale), Image.NEAREST).save(path)


def main():
    ap = argparse.ArgumentParser(description="Simulador MIPS_S + display da DE0")
    ap.add_argument("prog")
    ap.add_argument("data")
    ap.add_argument("--frames", type=int, default=600, help="quadros de VGA a simular (60 = 1 s)")
    ap.add_argument("--script", default="demo", help="'demo' (joga sozinho), 'gameover' (fica parado e reinicia) ou 'nada'")
    ap.add_argument("--png", nargs="*", type=int, default=[],
                    help="quadros de VGA para salvar como PNG")
    ap.add_argument("--gif", help="salva a partida como GIF")
    ap.add_argument("--out", default=".")
    ap.add_argument("--mhz", type=float, default=50, help="clock do processador")
    a = ap.parse_args()
    global CYCLES_PER_FRAME, CPU_HZ
    CPU_HZ = int(a.mhz * 1e6)
    CYCLES_PER_FRAME = round(CPU_HZ / (25_000_000 / (800 * 525)))

    instrs = m2i.parse_text_dump(a.prog, TEXT_BASE)
    prog = [m2i.patch_instruction(w)[0] for _, w, _ in instrs]
    data = m2i.parse_data_dump(a.data, DATA_BASE)

    def demo_keys(f):
        if f < 30:
            return 0
        if f < 40:
            return KEY_B
        phase = (f // 45) % 2
        k = KEY_L if phase else KEY_R
        if f % 8 < 4:
            k |= KEY_B
        return k

    def gameover_keys(f):
        if 30 <= f < 40:
            return KEY_B
        if 150 <= f < 155:
            return KEY_L
        if f >= a.frames - 120 and f % 20 < 10:
            return KEY_B
        return 0

    keys = {"demo": demo_keys, "gameover": gameover_keys}.get(a.script, lambda f: 0)
    cpu = MipsS(prog, data, keys)

    limit = a.frames * CYCLES_PER_FRAME
    busy = []
    last_work = 0
    shown = 0
    try:
        while cpu.cycles < limit:
            cpu.step()
            if len(cpu.frames_shown) != shown:
                shown = len(cpu.frames_shown)
                work = cpu.cycles - cpu.skipped
                busy.append(work - last_work)
                last_work = work
    except SimError as e:
        print("ERRO:", e)
        sys.exit(1)

    os.makedirs(a.out, exist_ok=True)
    print(f"Simulados {a.frames} quadros de VGA ({a.frames/60:.1f} s), "
          f"{cpu.instrs} instrucoes, {len(cpu.frames_shown)} telas desenhadas pelo jogo")
    if busy:
        print(f"Trabalho do processador por tela: media {sum(busy)/len(busy)/CPU_HZ*1000:.2f} ms, "
              f"pior caso {max(busy)/CPU_HZ*1000:.2f} ms a {CPU_HZ/1e6:.0f} MHz "
              f"(limite p/ 60 FPS: 16,8 ms -> folga de {16.8/(max(busy)/CPU_HZ*1000):.1f}x)")

    timeline = []
    j = 0
    for f in range(a.frames):
        t = f * CYCLES_PER_FRAME
        while j + 1 < len(cpu.frames_shown) and cpu.frames_shown[j + 1][0] <= t:
            j += 1
        timeline.append(cpu.frames_shown[j][1] if cpu.frames_shown and cpu.frames_shown[0][0] <= t
                        else bytes(FB_SIZE))
    for f in a.png:
        if f < len(timeline):
            p = os.path.join(a.out, f"tela_{f:04d}.png")
            save_png(timeline[f], p)
            print("salvo", p)
    if a.gif:
        from PIL import Image
        imgs = []
        for f in range(0, len(timeline), 3):
            im = Image.new("RGB", (64, 64))
            im.putdata([rgb(c) for c in timeline[f]])
            imgs.append(im.resize((256, 256), Image.NEAREST))
        imgs[0].save(os.path.join(a.out, a.gif), save_all=True, append_images=imgs[1:],
                     duration=50, loop=0)
        print("salvo", os.path.join(a.out, a.gif))


if __name__ == "__main__":
    main()
