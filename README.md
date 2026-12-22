# Formal Verification: a narrated, animated beginner course

**Open the course:** https://rohitkverma1998.github.io/formal-verification-course/

**Watch on YouTube:** [Formal Verification playlist](https://www.youtube.com/playlist?list=PLVWpIDxqivZ8) on the
[VLSI From Zero](https://www.youtube.com/@VLSIFromZero) channel, with exact English captions.

Five lessons, each about 50 minutes, played in the browser with a voice you can choose (Microsoft Edge has a good
English (India) voice, "Neerja"). Every term is defined and every idea is shown step by step on an example.

1. **Why formal?** What formal verification is, where it fits next to simulation, its limits, and how teams make it scale.
   ([video](https://youtu.be/QbTJ0MiHRv4))
2. **Inside the tools.** BDDs, SAT, model checking, bounded model checking and induction.
   ([video](https://youtu.be/WJ41QDNlebM))
3. **SystemVerilog Assertions.** Immediate and concurrent assertions, sequences, properties, implication and sampled-value functions.
   ([video](https://youtu.be/tXRB-B7ZsQk))
4. **Formal property verification.** Bringing up FPV step by step on a small design: covers first, assumptions,
   assertions, clocks and resets, then four real debug runs; FPV versus simulation and the four ways to use it.
   ([video](https://youtu.be/D1FAe19fcV4))
5. **Formal for design exploration.** How designers use formal on brand-new RTL before any testbench exists: covers as
   questions, the exploration loop, bug or illegal input, the over-constraint trap, shrinking a design, and handing the
   properties on. ([video](https://youtu.be/SWKhuGwfa1Y))

Each lesson also has an interview-style drill, and a **Real interview questions** list: questions people report being
asked, copied from public pages with a link to each source (and the company, when the page names it), with short
answers written for this course.

The explanations, the examples and the small made-up demo designs (a toy cache, a FIFO, an arbiter, a delay line, a debug-port unlock block and a credit-based sender) are written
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

Real interview questions with our answers (also in each lesson's **★ Real interview questions** tab, with a Print button):
[Lesson 1](https://rohitkverma1998.github.io/formal-verification-course/revision/lesson-1-real-questions.pdf) ·
[Lesson 2](https://rohitkverma1998.github.io/formal-verification-course/revision/lesson-2-real-questions.pdf) ·
[Lesson 3](https://rohitkverma1998.github.io/formal-verification-course/revision/lesson-3-real-questions.pdf) ·
[Lesson 4](https://rohitkverma1998.github.io/formal-verification-course/revision/lesson-4-real-questions.pdf)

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

### Run it yourself

```sh
cd examples
python3 run_examples.py          # needs ebmc on PATH, or EBMC=/path/to/ebmc
```

It runs every check (each takes well under a second) and writes `results/summary.txt` plus, for every failure, the
shortest counterexample as a table (`results/*.trace.txt`). Each design has three files: `x.sv` (the design),
`x_props.sv` (its properties) and `x_formal.sv` (a small top that connects the two). Planted bugs and lesson variants
are switched on with `-D BUG`, `-D HELPER`, `-D DEFAULTS`, `-D SAME_CYCLE`, `-D NO_DISABLE`, `-D VAR_DELAY`, `-D PLAN`, `-D TYPO`, `-D LOOSE`, `-D NO_TM_ASSUME`, `-D NO_OWED_ASSUME`, `-D OVER` and `-D BIG`. Covers get their shortest trace too.
