#!/usr/bin/env python3
"""Make the three gate netlists of the equivalence demo from sacc.sv with the free Yosys synthesis tool.

    python3 make_netlists.py

sacc_gates.v      plain synthesis: 53 simple gates + 8 flops named acc[0..7]   (equivalent)
sacc_gates_eco.v  the same netlist after a hand edit (an "ECO") with one wrong gate  (NOT equivalent)
sacc_gates_inv.v  the same function, but each flop stores its acc bit INVERTED and is named acc_n_reg_N_,
                  so matching flops by name finds no partner for any of them
"""
import os, re, shutil, subprocess

HERE = os.path.dirname(os.path.abspath(__file__))
OSS = os.path.expanduser("~/.local/oss-cad-suite/bin/yosys")        # the free OSS CAD Suite build
YOSYS = os.environ.get("YOSYS") or (OSS if os.path.exists(OSS) else shutil.which("yosys"))


def main():
    out = os.path.join(HERE, "_synth.v")
    subprocess.run([YOSYS, "-q", "-p", "read_verilog sacc.sv; synth -top sacc; "
                    "abc -g AND,NAND,OR,NOR,XOR,XNOR,ANDNOT,ORNOT,MUX; opt_clean; write_verilog -noattr _synth.v"],
                   cwd=HERE, check=True)
    net = open(out).read()
    os.remove(out)
    net = re.sub(r"^/\*.*?\*/\n", "", net, flags=re.S)               # drop the tool banner
    head = "// Gate netlist of sacc.sv made by Yosys synthesis (make_netlists.py). Each assign is one gate.\n"
    open(os.path.join(HERE, "sacc_gates.v"), "w").write(head + net.replace("module sacc(", "module sacc_gates("))
    # A hand edit of the netlist (an ECO) with one wrong gate: bit 1 of the sum must be an XNOR, it became a NOR.
    good = "assign _043_ = ~(_018_ ^ _019_);"
    assert good in net, "synthesis output changed: pick the ECO gate again"
    eco = net.replace(good, "assign _043_ = ~(_018_ | _019_);   // hand ECO: was ~(_018_ ^ _019_)")
    open(os.path.join(HERE, "sacc_gates_eco.v"), "w").write(
        "// sacc_gates.v after a hand edit (an ECO) that typed one wrong gate.\n" + eco.replace("module sacc(", "module sacc_gates_eco("))
    # The same function, but synthesis stored every acc bit INVERTED (a common speed trick) in flops named
    # acc_n_reg_0_ .. acc_n_reg_7_: no flop has a partner with the same name, and each holds the opposite value.
    inv = net.replace("module sacc(", "module sacc_gates_inv(")
    inv = inv.replace("  reg [7:0] acc;\n", "".join(f"  reg acc_n_reg_{i}_;\n" for i in range(8)))
    inv = re.sub(r"if \(rst\) acc\[(\d)\] <= 1'h0;", r"if (rst) acc_n_reg_\1_ <= 1'h1;", inv)
    inv = re.sub(r"else if \(en\) acc\[(\d)\] <= (_\d+_);", r"else if (en) acc_n_reg_\1_ <= ~\2;", inv)
    inv = re.sub(r"\bacc\[(\d)\]", r"~acc_n_reg_\1_", inv)
    inv = inv.replace("assign sum = acc;", "assign sum = ~{" + ", ".join(f"acc_n_reg_{i}_" for i in range(7, -1, -1)) + "};")
    open(os.path.join(HERE, "sacc_gates_inv.v"), "w").write(
        "// The same function as sacc_gates.v, but every acc bit is stored INVERTED in flops named acc_n_reg_0_ .. 7_.\n" + inv)


if __name__ == "__main__":
    main()
