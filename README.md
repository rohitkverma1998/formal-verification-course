# Formal Verification: a narrated, animated beginner course

**Open the course:** https://rohitkverma1998.github.io/formal-verification-course/

**Watch on YouTube:** [Formal Verification playlist](https://www.youtube.com/playlist?list=PLVWpIDxqivZ8) on the
[VLSI From Zero](https://www.youtube.com/@VLSIFromZero) channel, with exact English captions.

Three lessons, each about 50 minutes, played in the browser with a voice you can choose (Microsoft Edge has a good
English (India) voice, "Neerja"). Every term is defined and every idea is shown step by step on an example.

1. **Why formal?** What formal verification is, where it fits next to simulation, its limits, and how teams make it scale.
   ([video](https://youtu.be/rM7Dezk4XHI))
2. **Inside the tools.** BDDs, SAT, model checking, bounded model checking and induction.
   ([video](https://youtu.be/SjFaf0oJFO0))
3. **SystemVerilog Assertions.** Immediate and concurrent assertions, sequences, properties, implication and sampled-value functions.
   ([video](https://youtu.be/SWMA4Qc5Kw8))

Each lesson also has an interview-style drill.

The explanations, the examples and the small made-up demo design (a toy cache, a FIFO and an arbiter) are written
for this course.

The whole course is one file, `index.html`, with no build step and no tracking.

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
| 3 · Implication | `\|->` REFUTED vs `\|=>` passing on a registered arbiter |
| 3 · Reset and disable iff | the same rule without `disable iff` fails during reset |
| 3 · Planning properties | the lesson's own property plan run for real: two timing mistakes found and fixed |

### Run it yourself

```sh
cd examples
python3 run_examples.py          # needs ebmc on PATH, or EBMC=/path/to/ebmc
```

It runs every check (each takes well under a second) and writes `results/summary.txt` plus, for every failure, the
shortest counterexample as a table (`results/*.trace.txt`). Each design has three files: `x.sv` (the design),
`x_props.sv` (its properties) and `x_formal.sv` (a small top that connects the two). Planted bugs and lesson variants
are switched on with `-D BUG`, `-D HELPER`, `-D SAME_CYCLE`, `-D NO_DISABLE` and `-D PLAN`.
