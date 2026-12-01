#!/usr/bin/env python3
import argparse
from pathlib import Path
import re
import sys

TEXT_BASE = 0x00400000
DATA_BASE = 0x10010000

HEX8 = r"(?:0x)?([0-9a-fA-F]{8})"


def parse_text_dump(path, base):
    out = []
    seq_addr = base
    with open(path, encoding="utf-8", errors="replace") as f:
        for n, raw in enumerate(f, 1):
            line = raw.strip()
            if not line:
                continue
            m = re.match(r"^0x([0-9a-fA-F]{8})\s+0x([0-9a-fA-F]{8})\s*(.*)$", line)
            if m:
                out.append((int(m.group(1), 16), int(m.group(2), 16),
                            " ".join(m.group(3).split())))
                continue
            m = re.match(r"^" + HEX8 + r"$", line)
            if m:
                out.append((seq_addr, int(m.group(1), 16), ""))
                seq_addr += 4
                continue
            if n > 1 and not line.lower().startswith("address"):
                print(f"  aviso: {path}:{n}: linha ignorada: {line[:60]}")
    return out


def parse_data_dump(path, base):
    words = {}
    seq_addr = base
    with open(path, encoding="utf-8", errors="replace") as f:
        for n, raw in enumerate(f, 1):
            toks = raw.split()
            if not toks:
                continue
            if all(re.fullmatch(HEX8, t) for t in toks):
                if len(toks) >= 2 and toks[0].lower().startswith("0x"):
                    addr = int(toks[0], 16)
                    for i, t in enumerate(toks[1:]):
                        words[addr + 4 * i] = int(t, 16)
                    continue
                if len(toks) == 1:
                    words[seq_addr] = int(toks[0], 16)
                    seq_addr += 4
                    continue
            if n > 1 and not raw.strip().lower().startswith("address"):
                print(f"  aviso: {path}:{n}: linha ignorada (enderecos/dados "
                      f"precisam estar em hexadecimal no MARS): {raw.strip()[:60]}")
    return words


R_FUNCT = {0x21: "addu", 0x23: "subu", 0x24: "and", 0x25: "or", 0x26: "xor",
           0x27: "nor", 0x04: "sllv", 0x07: "srav", 0x06: "srlv",
           0x2A: "slt", 0x2B: "sltu"}
I_OPS = {0x09: "addiu", 0x0C: "andi", 0x0D: "ori", 0x0E: "xori", 0x24: "lbu",
         0x23: "lw", 0x28: "sb", 0x2B: "sw", 0x0A: "slti", 0x0B: "sltiu",
         0x04: "beq", 0x05: "bne", 0x02: "j", 0x03: "jal"}
KNOWN_BAD = {0x08: "addi (troque por addiu)", 0x20: "lb (use lbu)",
             0x21: "lh", 0x25: "lhu", 0x29: "sh", 0x07: "bgtz",
             0x1C: "mul/madd (use multu + mflo)"}


def mips_s_name(w):
    op = (w >> 26) & 0x3F
    rs = (w >> 21) & 0x1F
    rt = (w >> 16) & 0x1F
    low11 = w & 0x7FF
    funct = w & 0x3F
    if op == 0:
        if (w >> 21) == 0 and funct in (0x00, 0x03, 0x02):
            return {0x00: "sll", 0x03: "sra", 0x02: "srl"}[funct]
        if low11 in R_FUNCT:
            return R_FUNCT[low11]
        if rt == 0 and low11 == 0x09:
            return "jalr"
        if (w & 0x1FFFFF) == 0x08:
            return "jr"
        if (w & 0xFFFF) == 0x19:
            return "multu"
        if (w & 0xFFFF) == 0x1B:
            return "divu"
        if (w >> 16) == 0 and low11 == 0x10:
            return "mfhi"
        if (w >> 16) == 0 and low11 == 0x12:
            return "mflo"
        return None
    if op == 0x0F:
        return "lui" if rs == 0 else None
    if op == 0x06:
        return "blez" if rt == 0 else None
    if op == 0x01:
        return "bgez" if rt == 1 else None
    return I_OPS.get(op)


def patch_instruction(w):
    op = (w >> 26) & 0x3F
    if op == 0x08:
        return (w & 0x03FFFFFF) | (0x09 << 26), "addi -> addiu"
    if op == 0 and (w & 0x7FF) == 0x20:
        return (w & ~0x3F) | 0x21, "add -> addu"
    if op == 0 and (w & 0x7FF) == 0x22:
        return (w & ~0x3F) | 0x23, "sub -> subu"
    return w, None


def explain_bad(w):
    op = (w >> 26) & 0x3F
    if op == 0 and (w & 0x3F) == 0x0C:
        return "syscall (nao existe no hardware; tire do programa da placa)"
    if op == 0 and (w & 0x3F) == 0x20:
        return "add (troque por addu)"
    if op == 0 and (w & 0x3F) == 0x22:
        return "sub (troque por subu)"
    if op == 0x01:
        return "bltz/bgezal/... (so bgez existe)"
    return KNOWN_BAD.get(op, f"opcode 0x{op:02x} desconhecido")


def write_mif(path, width, values):
    depth = len(values)
    digits = width // 4
    with open(path, "w") as f:
        f.write(f"WIDTH={width};\nDEPTH={depth};\n")
        f.write("ADDRESS_RADIX=HEX;\nDATA_RADIX=HEX;\nCONTENT BEGIN\n")
        for a, v in enumerate(values):
            f.write(f"  {a:X} : {v:0{digits}X};\n")
        f.write("END;\n")


def vhdl_aggregate(values, digits):
    lines = []
    for index, value in enumerate(values):
        if value != 0:
            lines.append(f'    {index} => x"{value:0{digits}x}",')
    lines.append(f'    others => x"{0:0{digits}x}"')
    return "\n".join(lines)


def write_pkg(path, prog_bits, data_bits, prog, lanes):
    with open(path, "w") as f:
        f.write(f"""library ieee;
use ieee.std_logic_1164.all;

package mem_init_pkg is
  constant PROG_ADDR_BITS : natural := {prog_bits};
  constant DATA_ADDR_BITS : natural := {data_bits};

  type word_array is array (natural range <>) of std_logic_vector(31 downto 0);
  type byte_array is array (natural range <>) of std_logic_vector(7 downto 0);
  subtype data_lane is byte_array(0 to 2**DATA_ADDR_BITS-1);

  constant PROG_INIT : word_array(0 to 2**PROG_ADDR_BITS-1) := (
{vhdl_aggregate(prog, 8)}
  );

""")
        for lane, values in enumerate(lanes):
            values_vhdl = vhdl_aggregate(values, 2)
            f.write(f"  constant DATA_INIT_{lane} : data_lane := (\n{values_vhdl}\n  );\n\n")

        f.write("""  function data_init(lane : natural) return data_lane;
end package;

package body mem_init_pkg is
  function data_init(lane : natural) return data_lane is
  begin
    case lane is
      when 0      => return DATA_INIT_0;
      when 1      => return DATA_INIT_1;
      when 2      => return DATA_INIT_2;
      when others => return DATA_INIT_3;
    end case;
  end function;
end package body;
""")


def read_args():
    parser = argparse.ArgumentParser(description="Dumps do MARS -> memorias do MIPS_S (Intel/Quartus)")
    parser.add_argument("prog", help="dump do segmento .text (ex.: prog.txt)")
    parser.add_argument("data", nargs="?", help="dump do segmento .data (ex.: data.txt)")
    parser.add_argument("-o", "--out-dir", default=".", help="pasta de saida (padrao: atual)")
    parser.add_argument("--prog-bits", type=int, default=10,
                        help="bits de endereco da ROM (10 = 1024 instrucoes)")
    parser.add_argument("--data-bits", type=int, default=11,
                        help="bits de endereco da RAM em palavras (11 = 8 KB)")
    parser.add_argument("--no-patch", action="store_true",
                        help="NAO trocar addi/add/sub por addiu/addu/subu")
    parser.add_argument("--allow-invalid", action="store_true",
                        help="gera os arquivos mesmo com instrucoes fora do MIPS_S")
    return parser.parse_args()


def build_program(path, depth, no_patch, allow_invalid):
    print(f"Lendo programa: {path}")
    instructions = parse_text_dump(path, TEXT_BASE)
    if not instructions:
        sys.exit("ERRO: nenhuma instrucao encontrada no dump do programa.")
    prog = [0] * depth
    bad = 0
    patched = {}
    for addr, word, src in instructions:
        if not no_patch:
            word, what = patch_instruction(word)
            if what:
                patched[what] = patched.get(what, 0) + 1
        idx = (addr - TEXT_BASE) // 4
        if addr % 4 or not 0 <= idx < depth:
            sys.exit(f"ERRO: instrucao em 0x{addr:08x} fora da ROM "
                     f"(0x{TEXT_BASE:08x}..0x{TEXT_BASE + 4*depth - 1:08x}). "
                     f"Programa grande demais? Aumente --prog-bits.")
        prog[idx] = word
        if mips_s_name(word) is None:
            bad += 1
            print(f"  INSTRUCAO NAO SUPORTADA em 0x{addr:08x}: 0x{word:08x}  "
                  f"-> {explain_bad(word)}" + (f"   [{src}]" if src else ""))
    for what, n in patched.items():
        print(f"  trocado automaticamente: {what}  ({n}x)")
    print(f"  {len(instructions)} instrucoes ({100*len(instructions)/depth:.0f}% da ROM de {depth})")

    if bad and not allow_invalid:
        sys.exit(f"\n{bad} instrucao(oes) fora do subconjunto MIPS_S. Corrija o .asm "
                 f"(ou use --allow-invalid para gerar mesmo assim).")
    return prog


def build_data(path, depth):
    lanes = [[0] * depth for _ in range(4)]
    if not path:
        return lanes

    print(f"Lendo dados: {path}")
    words = parse_data_dump(path, DATA_BASE)
    used = 0
    for addr, word in sorted(words.items()):
        idx = (addr - DATA_BASE) // 4
        if not 0 <= idx < depth:
            if word != 0:
                sys.exit(f"ERRO: dado nao nulo em 0x{addr:08x}, fora da RAM de "
                         f"{depth*4} bytes.")
            continue
        for lane in range(4):
            lanes[lane][idx] = (word >> (8 * lane)) & 0xFF
        if word:
            used = max(used, idx + 1)
    print(f"  {len(words)} palavras lidas; dados ocupam ~{used*4} bytes dos {depth*4}"
          f" (o resto fica para a pilha)")
    return lanes


def main():
    args = read_args()
    prog = build_program(args.prog, 2 ** args.prog_bits, args.no_patch, args.allow_invalid)
    lanes = build_data(args.data, 2 ** args.data_bits)

    output = Path(args.out_dir)
    output.mkdir(parents=True, exist_ok=True)
    write_pkg(output / "mem_init_pkg.vhd", args.prog_bits, args.data_bits, prog, lanes)
    write_mif(output / "prog.mif", 32, prog)
    for lane, values in enumerate(lanes):
        write_mif(output / f"data_b{lane}.mif", 8, values)
    print(f"Arquivos gerados em {output}")


if __name__ == "__main__":
    main()
