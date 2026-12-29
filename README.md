# Formal Verification: a narrated, animated beginner course

**Open the course:** https://rohitkverma1998.github.io/formal-verification-course/

**Watch on YouTube:** [Formal Verification playlist](https://www.youtube.com/playlist?list=PLVWpIDxqivZ8) on the
[VLSI From Zero](https://www.youtube.com/@VLSIFromZero) channel, with exact English captions.

Nine lessons, each about 50 minutes, played in the browser with a voice you can choose (Microsoft Edge has a good
English (India) voice, "Neerja"). Every term is defined and every idea is shown step by step on an example.

1. **Why formal?** What formal verification is, where it fits next to simulation, its limits, and how teams make it scale.
   ([video](https://youtu.be/WOaiJ5cJxSA))
2. **Inside the tools.** BDDs, SAT, model checking, bounded model checking and induction.
   ([video](https://youtu.be/vIKM4nvU4i0))
3. **SystemVerilog Assertions.** Immediate and concurrent assertions, sequences, properties, implication and sampled-value functions.
   ([video](https://youtu.be/X2uNojyYAVE))
4. **Formal property verification.** Bringing up FPV step by step on a small design: covers first, assumptions,
   assertions, clocks and resets, then four real debug runs; FPV versus simulation and the four ways to use it.
   ([video](https://youtu.be/Vs24gNzC2xQ))
5. **Formal for design exploration.** How designers use formal on brand-new RTL before any testbench exists: covers as
   questions, the exploration loop, bug or illegal input, the over-constraint trap, shrinking a design, and handing the
   properties on. ([video](https://youtu.be/5lVSCJlPMW8))
6. **Formal to verify a design.** How verification engineers use formal on a finished block: the FPV plan, end-to-end
   checks that follow one byte, bug hunting (bounded runs and their blind spots, reaching a deep bug), then signoff
   (full proofs with induction and helper facts, a planted-bug check, an assumption audit, exit criteria).
   ([video](https://youtu.be/HACOiqPxuDM))
7. **Formal apps.** Ready-made formal flows for one job each: connectivity checks generated from a connection table
   (swapped wires, an inverted mux, a dead source), X propagation with two copies of the design (a bug that plain
   simulation hides), register checks generated from a register map (reset value, write-1-to-clear, address decode),
   full proofs, and a tour of the other apps.
   ([video](https://youtu.be/NAgy-XSUr2Y))
8. **Formal equivalence verification.** Proving two versions of a design behave the same: where it runs in a chip
   flow, key points and logic cones, an RTL design against its gate netlist (a bad hand edit found, flops that do not
   match by name), sequential equivalence for a re-encoded state machine (full proof with a state map, two planted
   bugs), don't cares, setup and debugging.
   ([video](https://youtu.be/vPQRQq57DcU))
9. **False positives in formal.** When a formal pass is wrong: one real bug hidden eight ways (a bound that is too
   small, an over-strong assumption, assumptions that contradict, reset held for ever, an assume typed for an assert,
   a vacuous check, a check that can never fail, checks that were never built), and how to catch each one with covers,
   status words, check counts and mutation testing.
   ([video](https://youtu.be/dL80xcu24kw))

Each lesson also has an interview-style drill, and a **Real interview questions** list: questions people report being
asked, copied from public pages with a link to each source (and the company, when the page names it), with short
answers written for this course.

The explanations, the examples and the small made-up demo designs (a toy cache, a FIFO, an arbiter, a delay line, a debug-port unlock block, a credit-based sender, a 2-entry valid/ready buffer, a tiny chip top, a 2-stage pipeline, a register block, a saturating accumulator, a packet controller and a job unit) are written
for this course.

The whole course is one file, `index.html`, with no build step and no tracking.

## Printable revision sheets (A4)

Interview-style questions, one sheet per lesson, for revision: Part A short answers, Part B multiple choice. Each comes in two versions: with the
answers next to the questions, or with blank space so you can write your own answers and check them later.
They are also inside the course page: open a lesson and pick the **🖨 Revision sheet** tab, switch between "With answers"
and "Blank", and press Print.

| Lesson | With answers | Blank practice sheet |
|---|---|---|
| 1 · Why formal verification? (65 short answer + 35 multiple choice) | [PDF](https://rohitkverma1998.github.io/formal-verification-course/revision/lesson-1-answers.pdf) | [PDF](https://rohitkverma1998.github.io/formal-verification-course/revision/lesson-1-practice.pdf) |
| 2 · Inside a formal tool (69 short answer + 38 multiple choice) | [PDF](https://rohitkverma1998.github.io/formal-verification-course/revision/lesson-2-answers.pdf) | [PDF](https://rohitkverma1998.github.io/formal-verification-course/revision/lesson-2-practice.pdf) |
| 3 · SystemVerilog Assertions (78 short answer + 44 multiple choice) | [PDF](https://rohitkverma1998.github.io/formal-verification-course/revision/lesson-3-answers.pdf) | [PDF](https://rohitkverma1998.github.io/formal-verification-course/revision/lesson-3-practice.pdf) |
| 4 · Formal property verification (69 short answer + 37 multiple choice) | [PDF](https://rohitkverma1998.github.io/formal-verification-course/revision/lesson-4-answers.pdf) | [PDF](https://rohitkverma1998.github.io/formal-verification-course/revision/lesson-4-practice.pdf) |
| 5 · Formal for design exploration (59 short answer + 32 multiple choice) | [PDF](https://rohitkverma1998.github.io/formal-verification-course/revision/lesson-5-answers.pdf) | [PDF](https://rohitkverma1998.github.io/formal-verification-course/revision/lesson-5-practice.pdf) |
| 6 · Formal to verify a design (32 short answer + 21 multiple choice) | [PDF](https://rohitkverma1998.github.io/formal-verification-course/revision/lesson-6-answers.pdf) | [PDF](https://rohitkverma1998.github.io/formal-verification-course/revision/lesson-6-practice.pdf) |
| 7 · Formal apps (32 short answer + 22 multiple choice) | [PDF](https://rohitkverma1998.github.io/formal-verification-course/revision/lesson-7-answers.pdf) | [PDF](https://rohitkverma1998.github.io/formal-verification-course/revision/lesson-7-practice.pdf) |
| 8 · Formal equivalence verification (34 short answer + 22 multiple choice) | [PDF](https://rohitkverma1998.github.io/formal-verification-course/revision/lesson-8-answers.pdf) | [PDF](https://rohitkverma1998.github.io/formal-verification-course/revision/lesson-8-practice.pdf) |
| 9 · False positives in formal (36 short answer + 22 multiple choice) | [PDF](https://rohitkverma1998.github.io/formal-verification-course/revision/lesson-9-answers.pdf) | [PDF](https://rohitkverma1998.github.io/formal-verification-course/revision/lesson-9-practice.pdf) |

Real interview questions with our answers (also in each lesson's **★ Real interview questions** tab, with a Print button):
[Lesson 1](https://rohitkverma1998.github.io/formal-verification-course/revision/lesson-1-real-questions.pdf) ·
[Lesson 2](https://rohitkverma1998.github.io/formal-verification-course/revision/lesson-2-real-questions.pdf) ·
[Lesson 3](https://rohitkverma1998.github.io/formal-verification-course/revision/lesson-3-real-questions.pdf) ·
[Lesson 4](https://rohitkverma1998.github.io/formal-verification-course/revision/lesson-4-real-questions.pdf) ·
[Lesson 5](https://rohitkverma1998.github.io/formal-verification-course/revision/lesson-5-real-questions.pdf) ·
[Lesson 6](https://rohitkverma1998.github.io/formal-verification-course/revision/lesson-6-real-questions.pdf) ·
[Lesson 7](https://rohitkverma1998.github.io/formal-verification-course/revision/lesson-7-real-questions.pdf) ·
[Lesson 8](https://rohitkverma1998.github.io/formal-verification-course/revision/lesson-8-real-questions.pdf) ·
[Lesson 9](https://rohitkverma1998.github.io/formal-verification-course/revision/lesson-9-real-questions.pdf)

## Real tool results, inside the lessons

The demo designs are real SystemVerilog, checked with **EBMC**, a free, open-source formal tool
(https://github.com/diffblue/hw-cbmc/releases). The lessons show its actual output right where each idea is taught:

| Lesson, scene | What the tool shows |
|---|---|
| 1 · A worked assertion | the cache property PROVED; a planted bug REFUTED, with its 3-cycle counterexample |
| 1 · A worked cover | all four cache ways reachable |
| 2 · Bounded model checking | FIFO property "PROVED up to bound 20"; a planted bug and its shortest (11-cycle) counterexample |
| 2 · Induction and IC3 | k-induction INCONCLUSIVE, then PROVED with a helper invariant |
| 2 · BDD vs SAT | SAT-based proof in under a second; the BDD engine still running after 6 minutes |
| 3 · Clock edges and default clocking | `default clocking` + `default disable iff`: the short assertions PROVED, the same as the long ones |
| 3 · Implication | `\|->` REFUTED vs `\|=>` passing on a registered arbiter |
| 3 · Reset and disable iff | the same rule without `disable iff` fails during reset |
| 3 · Variable delays | `##delay` from a signal does not compile; a `generate` loop gives four PROVED copies; a planted late output REFUTED |
| 3 · Planning properties | the lesson's own property plan run for real: two timing mistakes found and fixed |
| 4 · Run 1 | a cover reached too early exposes a missing assumption (the test-mode pin) |
| 4 · Run 2 | a cover trace finds the key the RTL really accepts: a typo in a constant |
| 4 · Runs 3 and 4 | a wrong key that still opens the port (low-byte compare), then a clean run and full proofs by k-induction |
| 5 · Run 1 | a counterexample built from an illegal input (a credit returned that was never owed): add an assumption |
| 5 · Run 2 | three hints to one bug: an odd cover waveform, a "six sends in a row" cover never reached, and a 4-cycle counterexample (a returned credit is lost) |
| 5 · The over-constraint trap | a too-strong assumption makes every assertion pass, but a cover goes unreachable |
| 5 · Run 3 | after the fix: performance answers from cover traces, a design choice found (no bypass), full proofs by k-induction |
| 5 · Shrink to explore | the 32-credit design: a cover "not reached up to bound 12" is just too short a run (reached at cycle 33) |
| 6 · Hunt run 1 | the "follow one byte" data check fails at cycle 3 (a wrong slot written); the byte-count check cannot see it |
| 6 · Hunt run 2 | every check "PROVED up to bound 20", but the cover for the 255 counter is not reached: a blind spot |
| 6 · Reaching a deep bug | a 3-bit counter finds the wrap bug at cycle 10 in 0.2 s; the full-size run needs bound 260 (40 s); induction says INCONCLUSIVE |
| 6 · Signoff runs | k-induction INCONCLUSIVE on three checks; with a helper fact tying the pointers to the count, all PROVED (k = 6) |
| 6 · Can we trust the proofs? | a planted bug makes the signoff proofs fail; without the downstream assumption only the latency check fails |
| 7 · Connectivity | 7 checks generated from a connection table: swapped interrupts and an inverted pad mux fail at cycle 1; a timer tied off passes its check but its cover can never be reached; fixed, all 7 PROVED |
| 7 · X propagation | a real simulation keeps an error flag at 0 (X-optimism); two copies of the design find it at cycle 2, plus a counter without reset; fixed, all PROVED |
| 7 · Register checks | checks generated from a register map: a wrong reset value, a write-1-to-clear bit written like a normal one, an address-decode bug (one bug, six failures); full proofs with flop facts |
| 8 · RTL against gates | the free Yosys tool synthesises the accumulator (54 gates + 8 flops) and proves all 17 key points; a bad hand edit leaves 2 unproven (01 + 03 gives 06, not 04); inverted, renamed flops leave 0 of 9 proven until induction |
| 8 · Sequential equivalence | a binary and a one-hot state machine agree for 10 cycles; induction is INCONCLUSIVE even at depth 4, PROVED with a state map; a lost tail beat and a wrong reset state found |
| 9 · The honest run | a job unit's 4-cycle check fails at cycle 5: a request while busy restarts the job |
| 9 · Eight false passes | the same bug reported as a pass by bound 4, an over-strong assumption, contradictory assumptions, reset held in every cycle, an assume typed for an assert (the only exit code 0), a vacuous check and a check that can never fail; a run without its checks reports "no properties" |
| 9 · Catching them | the covers that were not reached in each broken run; three planted mutations of the fixed design, and the check that caught none of them |

### Run it yourself

```sh
cd examples
python3 run_examples.py          # needs ebmc on PATH, or EBMC=/path/to/ebmc
```

It runs every check (each takes well under a second) and writes `results/summary.txt` plus, for every failure, the
shortest counterexample as a table (`results/*.trace.txt`). Each design has three files: `x.sv` (the design),
`x_props.sv` (its properties) and `x_formal.sv` (a small top that connects the two). Planted bugs and lesson variants
are switched on with `-D BUG`, `-D HELPER`, `-D DEFAULTS`, `-D SAME_CYCLE`, `-D NO_DISABLE`, `-D VAR_DELAY`, `-D PLAN`, `-D TYPO`, `-D LOOSE`, `-D NO_TM_ASSUME`, `-D NO_OWED_ASSUME`, `-D OVER`, `-D BIG`, `-D BUG_DATA`, `-D BUG_WRAP`, `-D SMALL`, `-D STRONG`, `-D NO_GAP`, `-D BUG_SWAP`, `-D BUG_MUX`, `-D BUG_TIE`, `-D BUG_ERR`, `-D BUG_NORST`, `-D NO_SAME_BYTE`, `-D BUG_W1C`, `-D BUG_DECODE`, `-D BUG_RESET`, `-D FULL`, `-D ECO`, `-D MAP`, `-D BUG_SKIP`, `-D BUG_RST`, `-D CHECKS`, `-D CONTRA`, `-D RSTBUG`, `-D SWAP`, `-D WEAK`, `-D FIXED`, `-D MUT_EARLY`, `-D MUT_STUCK` and `-D MUT_WRAP`. Covers get their shortest trace too.

Lesson 7's apps: `chip/gen_conn.py` turns the connection table `chip/chip_conn.csv` into `chip_props.sv` and
`chip_formal.sv`; `regs/gen_regs.py` turns the register map `regs/regs.csv` into `regs_props.sv` and `regs_formal.sv`
(both are already generated; rerun them after editing a table). `xpipe/xpipe_formal.sv` holds the two copies for the
X check, and `xpipe/xpipe_sim.sv` is the plain simulation shown in the lesson (free Icarus Verilog:
`iverilog -g2012 -D BUG_ERR -D BUG_NORST -o sim xpipe.sv xpipe_sim.sv && vvp sim`).

Lesson 8's equivalence checks: `sacc/make_netlists.py` synthesises `sacc/sacc.sv` with the free **Yosys** tool
(part of the free OSS CAD Suite) into `sacc_gates.v`, plus the hand-edited `sacc_gates_eco.v` and the inverted-flop
`sacc_gates_inv.v`. `run_examples.py` then runs Yosys's key-point equivalence commands (`equiv_make`, `equiv_simple`,
`equiv_induct`, `equiv_status`) on each netlist if `yosys` is on PATH (or `YOSYS=/path/to/yosys`), and EBMC on the
cycle-by-cycle tops `sacc/sacc_formal.sv` (RTL against gates) and `pktfsm/pktfsm_formal.sv` (binary against one-hot).

Lesson 9's false passes: every run uses the same buggy `jobu/jobu.sv` and the same checks in `jobu/jobu_props.sv`;
only the setup changes (`-D OVER`, `-D CONTRA`, `-D RSTBUG`, `-D SWAP`, `-D WEAK`, `--bound 4`, or leaving out
`-D CHECKS`). `-D FIXED` removes the bug, and `-D MUT_EARLY`, `-D MUT_STUCK`, `-D MUT_WRAP` plant mutations in the fixed
design. `run_examples.py` also prints EBMC's exit code for each of these runs.
