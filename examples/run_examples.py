#!/usr/bin/env python3
"""Run every demo check from the course with the free EBMC model checker.

    python3 run_examples.py            # all checks
    EBMC=/path/to/ebmc python3 run_examples.py

Get EBMC (free, open source) from https://github.com/diffblue/hw-cbmc/releases.
Results go to results/summary.txt, results/summary.json and, for every
failing check, the shortest counterexample in results/<case>.trace.txt.
"""
import json, os, re, shutil, subprocess, sys, time

HERE = os.path.dirname(os.path.abspath(__file__))
EBMC = os.environ.get("EBMC") or shutil.which("ebmc") or os.path.expanduser("~/.local/ebmc/usr/bin/ebmc")
OUT = os.path.join(HERE, "results")

# name, design, extra options, defines, property to trace (if it fails), lesson/scene
CASES = [
    ("tcache_prove",      "tcache", ["--k-induction", "--bound", "1"], [],             None, "L1 S15"),
    ("tcache_covers",     "tcache", ["--bound", "10"],                 [],             None, "L1 S16"),
    ("tcache_bug",        "tcache", ["--bound", "10"],                 ["BUG"],        "cache_hit_when_present", "L1 S15"),
    ("fifo8_bmc",         "fifo8",  ["--bound", "20"],                 [],             None, "L2 S13"),
    ("fifo8_bug",         "fifo8",  ["--bound", "20"],                 ["BUG"],        "full_ptrs_meet", "L2 S13"),
    ("fifo8_induction",   "fifo8",  ["--k-induction", "--bound", "2"], [],             None, "L2 S14"),
    ("fifo8_helper",      "fifo8",  ["--k-induction", "--bound", "2"], ["HELPER"],     None, "L2 S14"),
    ("arb2_bmc",          "arb2",   ["--bound", "10"],                 [],             None, "L3 S18"),
    ("arb2_induction",    "arb2",   ["--k-induction", "--bound", "2"], [],             None, "L3 S18"),
    ("arb2_defaults",     "arb2",   ["--bound", "10"],                 ["DEFAULTS"],   None, "L3 S5"),
    ("arb2_same_cycle",   "arb2",   ["--bound", "10"],                 ["SAME_CYCLE"], "gnt0_same_cycle", "L3 S12"),
    ("arb2_no_disable",   "arb2",   ["--bound", "10"],                 ["NO_DISABLE"], "gnt0_no_disable", "L3 S14"),
    ("arb2_plan",         "arb2",   ["--bound", "20"],                 ["PLAN"],
     ["REQ[0].plan_2_gnt_needs_req", "REQ[0].plan_3_within_4"], "L3 S18"),
    # Lesson 3, the challenge of constants: a delay taken from a signal does not compile; a generate loop does
    ("dly_var_delay",     "dly",    ["--bound", "10"],                 ["VAR_DELAY"],  None, "L3 S16"),
    ("dly_generate",      "dly",    ["--bound", "10"],                 [],             None, "L3 S16"),
    ("dly_bug",           "dly",    ["--bound", "10"],                 ["BUG"],        "DEL[1].good_delay", "L3 S16"),
    # Lesson 4: bringing up FPV on the unlock block, one run per debug round (covers get a trace too)
    ("unlock_run1",       "unlock", ["--bound", "10"], ["TYPO", "LOOSE", "NO_TM_ASSUME"], ["unlocked_c", "only_w0"], "L4 run 1"),
    ("unlock_run2",       "unlock", ["--bound", "10"], ["TYPO", "LOOSE"], ["unlocked_c", "right_key_unlocks"], "L4 run 2"),
    ("unlock_run3",       "unlock", ["--bound", "10"], ["LOOSE"], ["only_w2"], "L4 run 3"),
    ("unlock_run4",       "unlock", ["--bound", "10"], [], ["unlocked_c", "relock_c"], "L4 run 4"),
    ("unlock_full",       "unlock", ["--k-induction", "--bound", "4"], [], None, "L4 run 4"),
    # Lesson 5: exploring a new design (credit-based sender) before any testbench exists
    ("credit_run1",       "credit", ["--bound", "12"], ["BUG", "NO_OWED_ASSUME"], ["credits_max"], "L5 run 1"),
    ("credit_run2",       "credit", ["--bound", "12"], ["BUG"], ["empty_c", "conserve"], "L5 run 2"),
    ("credit_over",       "credit", ["--bound", "12"], ["BUG", "OVER"], None, "L5 over-constrained"),
    ("credit_fixed",      "credit", ["--bound", "12"], [], ["stream6_c", "refill_c"], "L5 run 3"),
    ("credit_full",       "credit", ["--k-induction", "--bound", "2"], [], None, "L5 run 3"),
    ("credit_big12",      "credit", ["--bound", "12"], ["BIG"], None, "L5 shrink"),
    ("credit_big40",      "credit", ["--bound", "40"], ["BIG"], ["empty_c"], "L5 shrink"),
    # Lesson 6: verifying a delivered block (2-entry valid/ready buffer): bug hunting, then signoff
    ("sbuf_hunt1",        "sbuf", ["--bound", "12"], ["BUG_DATA", "BUG_WRAP"], ["data_ok", "out_hold"], "L6 hunt 1"),
    ("sbuf_hunt2",        "sbuf", ["--bound", "20"], ["BUG_WRAP"], ["slow_c"], "L6 hunt 2"),
    ("sbuf_small",        "sbuf", ["--bound", "20"], ["BUG_WRAP", "SMALL"], ["seen_sat", "sat_c"], "L6 hunt 3"),
    ("sbuf_deep",         "sbuf", ["--bound", "260"], ["BUG_WRAP"], None, "L6 hunt 3"),
    ("sbuf_wrap_ind",     "sbuf", ["--k-induction", "--bound", "6"], ["BUG_WRAP"], None, "L6 hunt 3"),
    ("sbuf_ind_plain",    "sbuf", ["--k-induction", "--bound", "6"], [], None, "L6 signoff 1"),
    ("sbuf_ind_k10",      "sbuf", ["--k-induction", "--bound", "10"], [], None, "L6 signoff 1"),
    ("sbuf_ind_k20",      "sbuf", ["--k-induction", "--bound", "20"], [], None, "L6 signoff 1"),
    ("sbuf_ind_k2",       "sbuf", ["--k-induction", "--bound", "2"], ["STRONG"], None, "L6 signoff 2"),
    ("sbuf_ind_k3",       "sbuf", ["--k-induction", "--bound", "3"], ["STRONG"], None, "L6 signoff 2"),
    ("sbuf_ind_k4",       "sbuf", ["--k-induction", "--bound", "4"], ["STRONG"], None, "L6 signoff 2"),
    ("sbuf_ind_k5",       "sbuf", ["--k-induction", "--bound", "5"], ["STRONG"], None, "L6 signoff 2"),
    ("sbuf_signoff",      "sbuf", ["--k-induction", "--bound", "6"], ["STRONG"], None, "L6 signoff 2"),
    ("sbuf_mutant",       "sbuf", ["--k-induction", "--bound", "6"], ["STRONG", "BUG_DATA"], None, "L6 signoff 3"),
    ("sbuf_no_gap",       "sbuf", ["--k-induction", "--bound", "6"], ["STRONG", "NO_GAP"], None, "L6 signoff 3"),
    ("sbuf_no_gap_bmc",   "sbuf", ["--bound", "12"], ["NO_GAP"], ["latency"], "L6 signoff 3"),
    ("sbuf_cover_small",  "sbuf", ["--bound", "20"], ["SMALL"], ["sat_c"], "L6 signoff 4"),
    # Lesson 7: formal apps. Checks generated from a table (chip/gen_conn.py, regs/gen_regs.py) or made
    # generic (xpipe: two copies of the design, every unknown value chosen separately in each copy)
    ("chip_run1",         "chip", ["--bound", "20"], ["BUG_SWAP", "BUG_MUX", "BUG_TIE"], ["uart_irq", "pad_tdo"], "L7 connectivity 1"),
    ("chip_run2",         "chip", ["--bound", "20"], ["BUG_TIE"], None, "L7 connectivity 2"),
    ("chip_dead",         "chip", ["--k-induction", "--bound", "1"], ["BUG_TIE"], None, "L7 connectivity 2"),
    ("chip_fixed",        "chip", ["--bound", "20"], [], ["timer_irq_c"], "L7 connectivity 3"),
    ("chip_full",         "chip", ["--k-induction", "--bound", "1"], [], None, "L7 connectivity 3"),
    ("xpipe_bugs",        "xpipe", ["--bound", "10"], ["BUG_ERR", "BUG_NORST"], ["err_known", "tag_known"], "L7 X 1"),
    ("xpipe_no_same",     "xpipe", ["--bound", "10"], ["NO_SAME_BYTE"], ["data_known"], "L7 X setup"),
    ("xpipe_fixed",       "xpipe", ["--bound", "10"], [], ["x_inside_c"], "L7 X 2"),
    ("xpipe_full",        "xpipe", ["--k-induction", "--bound", "3"], [], None, "L7 X 2"),
    ("regs_run1",         "regs", ["--bound", "8"], ["BUG_W1C", "BUG_DECODE", "BUG_RESET"], None, "L7 registers 1"),
    ("regs_reset",        "regs", ["--bound", "8"], ["BUG_RESET"], ["rd_SCRATCH"], "L7 registers 1"),
    ("regs_w1c",          "regs", ["--bound", "8"], ["BUG_W1C"], ["rd_IRQ"], "L7 registers 1"),
    ("regs_decode",       "regs", ["--bound", "8"], ["BUG_DECODE"], ["hw_EN"], "L7 registers 1"),
    ("regs_fixed",        "regs", ["--bound", "8"], [], None, "L7 registers 2"),
    ("regs_ind",          "regs", ["--k-induction", "--bound", "1"], [], None, "L7 registers 2"),
    ("regs_full",         "regs", ["--k-induction", "--bound", "1"], ["FULL"], None, "L7 registers 2"),
]

LINE = re.compile(r"^\[(?:\w+_formal\.props\.)?(.+?)\]\s.*?:?\s*(PROVED up to bound \d+|PROVED|REFUTED up to bound \d+|REFUTED|INCONCLUSIVE|ASSUMED|UNSUPPORTED[^\n]*)\s*$")


def ebmc(design, opts, defines, prop=None, json_out=None):
    top = design + "_formal"
    cmd = [EBMC, f"{design}.sv", f"{design}_props.sv", f"{design}_formal.sv",
           "--top", top, "--reset", f"{top}.rst==1"] + opts
    for d in defines:
        cmd += ["-D", d]
    if prop:
        cmd += ["--property", f"{top}.props.{prop}"]
    if json_out:
        cmd += ["--json-result", json_out]
    t = time.time()
    p = subprocess.run(cmd, cwd=os.path.join(HERE, design), capture_output=True, text=True, timeout=600)
    return cmd, p.stdout + p.stderr, time.time() - t


def statuses(text):
    out = {}
    for line in text.splitlines():
        m = LINE.match(line.strip())
        if m:
            out[m.group(1)] = m.group(2)
    return out


def is_cover(prop):
    return prop.endswith("_c")


def shortest_trace(name, design, defines, prop):
    """Raise the BMC bound one step at a time until the property fails (or, for a cover, is hit):
    that trace is the shortest."""
    for bound in range(1, 41):
        js = os.path.join(OUT, "_trace.json")
        _, text, _ = ebmc(design, ["--bound", str(bound)], defines, prop, js)
        if statuses(text).get(prop) == ("PROVED" if is_cover(prop) else "REFUTED"):
            props = json.load(open(js))["properties"]
            states = next(q for q in props if q["identifier"].endswith("." + prop))["trace"]["states"]
            os.remove(js)
            return bound, states
    return None, None


# Internal wires and data that do not help explain the failure.
HIDE = {"din", "dout", "mem", "do_push", "do_pop", "nxt", "tags", "w0", "w1", "v", "third_ok", "KEY", "RELOCK", "K0", "K1", "K2", "N"}
DECIMAL = {"credits", "count", "wr_ptr", "rd_ptr", "fill_tag", "lookup_tag", "tag", "level", "seen", "age", "ahead",
           "tag_a", "tag_b", "a.tag", "b.tag", "addr", "a", "mode", "m_MODE"}
HEX = {"key"}
BYTE = {"rdata", "wdata", "hw_status", "scratch", "d1", "d2", "in_data_a", "in_data_b", "out_data_a", "out_data_b",
        "d1_a", "d1_b", "a.d1", "b.d1", "a.d2", "b.d2", "a.out_data", "b.out_data", "a.in_data", "b.in_data"}


def trace_table(states):
    """Inputs and design signals, one column per clock cycle, like a waveform viewer."""
    rows = {}
    for cyc, state in enumerate(states):
        for v in state:
            n = v["display_name"]
            if ".props." in n or n.endswith(".clk"):
                continue
            n = n.split(".", 1)[1].replace("dut.", "")
            if n in HIDE or n.startswith("w_"):          # w_*: copies made by a generated formal top
                continue
            val = v["value"].strip()
            if val.startswith("{"):                       # an array: one row per element
                items = [x.strip() for x in val.strip("{} ").split(",")]
                pairs = [(f"{n}[{i}]", x) for i, x in enumerate(items)]
            else:
                pairs = [(n, val)]
            for name, x in pairs:
                m = re.fullmatch(r"(\d+)'([bh])([0-9A-Fa-f]+)", x)
                if n in HEX:                              # 16-bit words: 4 hex digits, like the spec
                    x = "%04X" % (int(m.group(3), 2 if m.group(2) == "b" else 16) if m else int(x))
                elif n in BYTE and (m or x.isdigit()):    # bytes: 2 hex digits, like the register map
                    x = "%02X" % (int(m.group(3), 2 if m.group(2) == "b" else 16) if m else int(x))
                elif m and (n in DECIMAL or m.group(2) == "h"):
                    x = str(int(m.group(3), 2 if m.group(2) == "b" else 16))
                elif m:
                    x = m.group(3)                        # binary digits, without the width
                rows.setdefault(name, [""] * len(states))[cyc] = x
    width = max(len(n) for n in rows) + 2
    head = "cycle".ljust(width) + "".join(f"{c:>7}" for c in range(len(states)))
    return "\n".join([head] + [n.ljust(width) + "".join(f"{x:>7}" for x in vals) for n, vals in rows.items()])


def main():
    if not os.path.exists(EBMC):
        sys.exit("EBMC not found: set EBMC=/path/to/ebmc or put ebmc on PATH")
    os.makedirs(OUT, exist_ok=True)
    summary, lines = [], []
    for name, design, opts, defines, prop, where in CASES:
        start = len(lines)
        cmd, text, secs = ebmc(design, opts, defines)
        st = statuses(text)
        if not st and "CONVERSION ERROR" in text:       # the tool refused the source: keep its message
            err = next((l.strip() for l in text.splitlines() if l.startswith("file ")), "CONVERSION ERROR")
            st = {"(does not compile)": err.split(": ", 1)[-1]}
        entry = {"case": name, "scene": where, "command": " ".join(["ebmc"] + cmd[1:]),
                 "seconds": round(secs, 2), "results": st}
        lines.append(f"== {name}  ({where}, {secs:.1f} s)\n   {entry['command']}")
        lines += [f"   {k:28} {v}" for k, v in st.items()]
        props = [prop] if isinstance(prop, str) else (prop or [])
        for pr in props:
            if st.get(pr) != ("PROVED" if is_cover(pr) else "REFUTED"):
                continue
            bound, states = shortest_trace(name, design, defines, pr)
            entry.setdefault("shortest_cover_trace_cycles" if is_cover(pr) else "shortest_counterexample_cycles", {})[pr] = bound
            fn = f"{name}.trace.txt" if len(props) == 1 else f"{name}.{re.sub(r'[^A-Za-z0-9_]+', '_', pr).strip('_')}.trace.txt"
            with open(os.path.join(OUT, fn), "w") as f:
                what = "is covered; shortest trace" if is_cover(pr) else "fails; shortest counterexample"
                f.write(f"{pr} {what}, {len(states)} cycles (0 = reset cycle)\n\n{trace_table(states)}\n")
            lines.append(f"   {pr}: shortest {'trace' if is_cover(pr) else 'counterexample'} {bound} cycles -> results/{fn}")
        summary.append(entry)
        print("\n".join(lines[start:]), flush=True)
    with open(os.path.join(OUT, "summary.json"), "w") as f:
        json.dump(summary, f, indent=1)
    with open(os.path.join(OUT, "summary.txt"), "w") as f:
        f.write("\n".join(lines) + "\n")


if __name__ == "__main__":
    main()
