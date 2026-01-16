import re

SIG_FILE = "signals.txt"
OUT_FILE = "inj_points.svh"

keep_patterns = [
    re.compile(r"/u_mac16/y$"),             # 100 个 MAC 输出
    re.compile(r"/u_fault_pack100mac/out16$"),
    re.compile(r"/sum_all$"),              # 如果你想加
]

WIDTH = 16

def keep(sig):
    return any(p.search(sig) for p in keep_patterns)

with open(SIG_FILE) as f:
    sigs = [ln.strip() for ln in f if ln.strip()]

targets = [s for s in sigs if keep(s)]

with open(OUT_FILE, "w") as o:
    o.write("// auto-generated fault injection points\n")
    o.write("// DO NOT EDIT MANUALLY\n\n")
    for s in targets:
        o.write(f'inj_pts.push_back(\'{{"{s}", {WIDTH}}});\n')

print(f"Generated {len(targets)} injection points.")
