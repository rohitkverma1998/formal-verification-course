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
    # Lesson 8: formal equivalence. sacc: the RTL against its gate netlist, cycle by cycle from reset (the
    # key-point runs with Yosys are in FEV_CASES below). pktfsm: sequential equivalence of two state encodings.
    ("sacc_seq",          "sacc", ["--bound", "6"], [], None, "L8 gates vs RTL"),
    ("sacc_seq_eco",      "sacc", ["--bound", "6"], ["ECO"], ["same_sum"], "L8 bad ECO"),
    ("sacc_seq_ind",      "sacc", ["--k-induction", "--bound", "1"], [], None, "L8 key points"),
    ("sacc_seq_map",      "sacc", ["--k-induction", "--bound", "1"], ["MAP"], None, "L8 key points"),
    ("pktfsm_bmc",        "pktfsm", ["--bound", "10"], [], ["long_c"], "L8 SEC 1"),
    ("pktfsm_ind",        "pktfsm", ["--k-induction", "--bound", "1"], [], None, "L8 SEC 2"),
    ("pktfsm_ind4",       "pktfsm", ["--k-induction", "--bound", "4"], [], None, "L8 SEC 2"),
    ("pktfsm_map",        "pktfsm", ["--k-induction", "--bound", "1"], ["MAP"], None, "L8 SEC 2"),
    ("pktfsm_skip",       "pktfsm", ["--bound", "10"], ["BUG_SKIP"], ["same_eop"], "L8 SEC 3"),
    ("pktfsm_rst",        "pktfsm", ["--bound", "10"], ["BUG_RST"], ["same_busy"], "L8 SEC 3"),
    # Lesson 9: false positives. jobu has a real bug (a request while busy restarts the job). Each setup
    # mistake below hides it: the check passes although the design is wrong. -D CHECKS builds the checks.
    ("jobu_honest",       "jobu",   ["--bound", "10"], ["CHECKS"], ["done_in_4"], "L9 honest run"),
    ("jobu_bound4",       "jobu",   ["--bound", "4"],  ["CHECKS"], None, "L9 bound too small"),
    ("jobu_over",         "jobu",   ["--bound", "10"], ["CHECKS", "OVER"], None, "L9 over-constraint"),
    ("jobu_contra",       "jobu",   ["--bound", "10"], ["CHECKS", "CONTRA"], None, "L9 contradiction"),
    ("jobu_reset",        "jobu",   ["--bound", "10"], ["CHECKS", "RSTBUG"], None, "L9 reset held"),
    ("jobu_swap",         "jobu",   ["--bound", "10"], ["CHECKS", "SWAP"], None, "L9 assume for assert"),
    ("jobu_weak",         "jobu",   ["--bound", "10"], ["CHECKS", "WEAK"], None, "L9 vacuous + tautology"),
    ("jobu_nochecks",     "jobu",   ["--bound", "10"], [], None, "L9 checks not built"),
    ("jobu_fixed",        "jobu",   ["--bound", "10"], ["CHECKS", "WEAK", "FIXED"], None, "L9 fixed design"),
    ("jobu_mut_early",    "jobu",   ["--bound", "10"], ["CHECKS", "WEAK", "FIXED", "MUT_EARLY"], None, "L9 mutation"),
    ("jobu_mut_stuck",    "jobu",   ["--bound", "10"], ["CHECKS", "WEAK", "FIXED", "MUT_STUCK"], None, "L9 mutation"),
    ("jobu_mut_wrap",     "jobu",   ["--bound", "10"], ["CHECKS", "WEAK", "FIXED", "MUT_WRAP"], ["cnt_ok", "job_end"], "L9 mutation"),
]

# Lesson 8: combinational equivalence with key points, run with the free Yosys tool (OSS CAD Suite).
# name, gate netlist (made by sacc/make_netlists.py), lesson/scene
FEV_CASES = [
    ("fev_plain", "sacc_gates",     "L8 run 1"),
    ("fev_eco",   "sacc_gates_eco", "L8 run 2"),
    ("fev_inv",   "sacc_gates_inv", "L8 run 3"),
]
_OSS = os.path.expanduser("~/.local/oss-cad-suite/bin/yosys")
YOSYS = os.environ.get("YOSYS") or (_OSS if os.path.exists(_OSS) else shutil.which("yosys"))
FEV_SCRIPT = ("read_verilog sacc.sv; prep -top sacc; rename sacc gold; design -stash gold; "
              "read_verilog {g}.v; prep -top {g}; rename {g} gate; design -stash gate; "
              "design -copy-from gold -as gold gold; design -copy-from gate -as gate gate; "
              "equiv_make gold gate equiv; hierarchy -top equiv; "
              "equiv_simple; equiv_status; equiv_induct; equiv_status")


def fev(gate):
    """Key-point equivalence of sacc.sv (golden) against a gate netlist: match points by name (equiv_make),
    prove each one from its own logic cone (equiv_simple), then try induction on what is left (equiv_induct)."""
    t = time.time()
    p = subprocess.run([YOSYS, "-p", FEV_SCRIPT.format(g=gate)], cwd=os.path.join(HERE, "sacc"),
                       capture_output=True, text=True, timeout=600)
    text, secs = p.stdout + p.stderr, time.time() - t
    matched = re.findall(r"Presumably equivalent wires: (\w+)_gold \(.*?\), \w+_gate", text)
    stats = re.findall(r"Of those cells (\d+) are proven and (\d+) are unproven", text)
    total = re.findall(r"Found (\d+) \$equiv cells in equiv", text)
    unproven = sorted(set(re.findall(r"Unproven \$equiv \S+: \\(\S+?)_gold( \[\d+\])?", text)))
    induct = "induction step holds" in text
    return {"matched": matched, "points": int(total[0]) if total else 0,
            "after_cones": stats[0] if stats else None, "after_induction": stats[-1] if stats else None,
            "unproven_after_cones": [a + b for a, b in unproven], "induction_proved_rest": induct}, secs


def cone_counterexample(gate, bit):
    """For a flop key point that failed: the first (acc, din) values, with en = 1, for which the gate
    netlist computes a different next value of acc[bit] than the RTL. Evaluates the netlist's gates directly."""
    src = open(os.path.join(HERE, "sacc", gate + ".v")).read()
    gates = re.findall(r"assign (_\d+_) = (.*?);", src)
    nxt = dict(re.findall(r"else if \(en\) acc\[(\d)\] <= (_\d+_);", src))
    for acc in range(256):
        for din in range(256):
            env = {}
            def val(e):
                e = re.sub(r"acc\[(\d)\]", lambda m: str(acc >> int(m.group(1)) & 1), e)
                e = re.sub(r"din\[(\d)\]", lambda m: str(din >> int(m.group(1)) & 1), e)
                e = re.sub(r"_\d+_", lambda m: str(env[m.group(0)]), e)
                return eval(e) & 1
            pending = list(gates)
            while pending:                         # gates are not in order: evaluate when inputs are known
                rest = []
                for n, e in pending:
                    try:
                        env[n] = val(e)
                    except KeyError:
                        rest.append((n, e))
                pending = rest
            s = acc + din
            gold = (0xFF if s > 255 else s) >> bit & 1
            gate_v = env[nxt[str(bit)]]
            if gold != gate_v:
                return {"acc": "%02X" % acc, "din": "%02X" % din, "rtl_next": "%02X" % (0xFF if s > 255 else s),
                        "bit": bit, "rtl_bit": gold, "gate_bit": gate_v}
    return None

# Designs that need more source files than <design>.sv / _props.sv / _formal.sv
EXTRA = {"sacc": ["sacc_gates.v", "sacc_gates_eco.v"]}

LINE = re.compile(r"^\[(?:\w+_formal\.props\.)?(.+?)\]\s.*?:?\s*(PROVED up to bound \d+|PROVED|REFUTED up to bound \d+|REFUTED|INCONCLUSIVE|ASSUMED|UNSUPPORTED[^\n]*)\s*$")


def ebmc(design, opts, defines, prop=None, json_out=None, with_rc=False):
    top = design + "_formal"
    cmd = [EBMC, f"{design}.sv"] + EXTRA.get(design, []) + [f"{design}_props.sv", f"{design}_formal.sv",
           "--top", top, "--reset", f"{top}.rst==1"] + opts
    for d in defines:
        cmd += ["-D", d]
    if prop:
        cmd += ["--property", f"{top}.props.{prop}"]
    if json_out:
        cmd += ["--json-result", json_out]
    t = time.time()
    p = subprocess.run(cmd, cwd=os.path.join(HERE, design), capture_output=True, text=True, timeout=600)
    if with_rc:
        return cmd, p.stdout + p.stderr, time.time() - t, p.returncode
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
DECIMAL = {"credits", "count", "cnt", "wr_ptr", "rd_ptr", "fill_tag", "lookup_tag", "tag", "level", "seen", "age", "ahead",
           "tag_a", "tag_b", "a.tag", "b.tag", "addr", "a", "mode", "m_MODE"}
HEX = {"key"}
BYTE = {"din", "sum_g", "sum_i", "gold.acc", "gate.acc", "rdata", "wdata", "hw_status", "scratch", "d1", "d2", "in_data_a", "in_data_b", "out_data_a", "out_data_b",
        "d1_a", "d1_b", "a.d1", "b.d1", "a.d2", "b.d2", "a.out_data", "b.out_data", "a.in_data", "b.in_data"}


# Lesson 8 tops hold two versions of a design: show the outputs once (top level) plus the state inside.
COPY_PREFIX = ("gold.", "gate.", "old_v.", "new_v.")
COPY_KEEP = {"gold.acc", "gate.acc"}


def trace_table(states, design=""):
    """Inputs and design signals, one column per clock cycle, like a waveform viewer."""
    rows = {}
    hide = HIDE - {"din"} if design == "sacc" else HIDE
    for cyc, state in enumerate(states):
        for v in state:
            n = v["display_name"]
            if ".props." in n or n.endswith(".clk"):
                continue
            n = n.split(".", 1)[1].replace("dut.", "")
            if n in hide or n.startswith("w_"):          # w_*: copies made by a generated formal top
                continue
            if n.startswith(COPY_PREFIX) and n not in COPY_KEEP:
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
        cmd, text, secs, rc = ebmc(design, opts, defines, with_rc=True)
        st = statuses(text)
        if not st and "no properties" in text:           # nothing was built to check: say so plainly
            st = {"(no properties)": "nothing was checked"}
        if not st and "CONVERSION ERROR" in text:       # the tool refused the source: keep its message
            err = next((l.strip() for l in text.splitlines() if l.startswith("file ")), "CONVERSION ERROR")
            st = {"(does not compile)": err.split(": ", 1)[-1]}
        entry = {"case": name, "scene": where, "command": " ".join(["ebmc"] + cmd[1:]),
                 "seconds": round(secs, 2), "results": st, "exit_code": rc}
        lines.append(f"== {name}  ({where}, {secs:.1f} s)\n   {entry['command']}")
        lines += [f"   {k:28} {v}" for k, v in st.items()]
        if where.startswith("L9"):                      # lesson 9 reads the exit code too
            lines.append(f"   exit code {rc}")
        props = [prop] if isinstance(prop, str) else (prop or [])
        for pr in props:
            if st.get(pr) != ("PROVED" if is_cover(pr) else "REFUTED"):
                continue
            bound, states = shortest_trace(name, design, defines, pr)
            entry.setdefault("shortest_cover_trace_cycles" if is_cover(pr) else "shortest_counterexample_cycles", {})[pr] = bound
            fn = f"{name}.trace.txt" if len(props) == 1 else f"{name}.{re.sub(r'[^A-Za-z0-9_]+', '_', pr).strip('_')}.trace.txt"
            with open(os.path.join(OUT, fn), "w") as f:
                what = "is covered; shortest trace" if is_cover(pr) else "fails; shortest counterexample"
                f.write(f"{pr} {what}, {len(states)} cycles (0 = reset cycle)\n\n{trace_table(states, design)}\n")
            lines.append(f"   {pr}: shortest {'trace' if is_cover(pr) else 'counterexample'} {bound} cycles -> results/{fn}")
        summary.append(entry)
        print("\n".join(lines[start:]), flush=True)
    if YOSYS and os.path.exists(YOSYS):
        for name, gate, where in FEV_CASES:
            res, secs = fev(gate)
            entry = {"case": name, "scene": where, "command": f"yosys -p \"{FEV_SCRIPT.format(g=gate)}\"",
                     "seconds": round(secs, 2), "fev": res}
            lines.append(f"== {name}  ({where}, {secs:.1f} s)\n   yosys equivalence: sacc.sv (gold) vs {gate}.v (gate)")
            lines.append(f"   matched by name: {', '.join(res['matched'])}")
            lines.append(f"   compare points: {res['points']}")
            lines.append(f"   after cone proofs (equiv_simple): {res['after_cones'][0]} proven, {res['after_cones'][1]} unproven")
            if res["unproven_after_cones"]:
                lines.append(f"   unproven after cone proofs: {', '.join(res['unproven_after_cones'])}")
            lines.append(f"   after induction (equiv_induct):   {res['after_induction'][0]} proven, {res['after_induction'][1]} unproven")
            for pt in res["unproven_after_cones"]:
                m = re.fullmatch(r"acc \[(\d)\]", pt)
                if m and res["after_induction"][1] != "0":
                    cex = cone_counterexample(gate, int(m.group(1)))
                    entry["cone_counterexample"] = cex
                    lines.append(f"   counterexample for acc[{cex['bit']}]: acc = {cex['acc']}, din = {cex['din']}, en = 1 -> "
                                 f"RTL next acc = {cex['rtl_next']} (bit {cex['bit']} = {cex['rtl_bit']}), gates give bit {cex['bit']} = {cex['gate_bit']}")
            summary.append(entry)
            print("\n".join(lines[-7:]), flush=True)
    else:
        print("Yosys not found: skipping the lesson 8 key-point runs (set YOSYS=/path/to/yosys)")
    with open(os.path.join(OUT, "summary.json"), "w") as f:
        json.dump(summary, f, indent=1)
    with open(os.path.join(OUT, "summary.txt"), "w") as f:
        f.write("\n".join(lines) + "\n")


if __name__ == "__main__":
    main()
