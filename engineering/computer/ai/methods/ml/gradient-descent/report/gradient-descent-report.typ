// Machine learning report: gradient descent variants.
// Leaf node: engineering/computer/ai/methods/ml/gradient-descent

#let meta = yaml("../keywords.yaml")

#set document(title: meta.title, author: "AshGrey")
#set text(font: ("Libertinus Serif", "Noto Serif CJK SC"), lang: "en", size: 10.5pt)
#set par(justify: true, leading: 0.65em)
#set heading(numbering: "1.")
#show heading: set text(font: ("Libertinus Sans", "Noto Sans CJK SC"))
#show math.equation: set text(font: "Libertinus Math")
#show math.equation.where(block: true): it => block(width: 100%, align(center, it))
#show raw: set text(font: ("Cascadia Code", "Noto Sans Mono CJK SC"))
#show raw.where(block: true): set text(size: 0.85em)
#show raw.where(block: false): set text(fill: orange)
#show link: set text(fill: blue)
#show figure: it => block(width: 100%, align(center, it))
#set table(inset: 4pt, stroke: 0.4pt + luma(190))

#let blue = rgb("#1f6fb2")
#let callout(body) = block(
  width: 100%,
  fill: luma(246),
  inset: (x: 11pt, y: 8pt),
  radius: 2pt,
  stroke: (left: 1.8pt + blue),
  body,
)

#align(center)[
  #text(size: 1.5em, weight: "bold")[#meta.title]
  #v(0.2em)
  #text(fill: gray)[Object: #meta.object · Topic: #meta.topic]
]
#v(0.3em)

#block(width: 100%, fill: luma(246), inset: (x: 10pt, y: 6pt), radius: 2pt)[
  *Keywords:* #meta.keywords.join("; ")
]

= Scope and essential question

#callout[
  *How does an optimizer reduce a loss when no closed-form solution is
  available, and why do full-batch, mini-batch, and stochastic gradient descent
  behave differently?*
]

Gradient descent is the standard iterative optimization method behind nearly
every modern machine-learning model. It repeatedly estimates the direction of
steepest loss increase and takes a small step in the opposite direction.

= The update rule

Let $theta$ be the vector of all model parameters and $cal(L)(theta)$ the loss.
The gradient descent update is

$ theta_(t+1) = theta_t - eta nabla_theta cal(L)(theta_t), $

where $eta > 0$ is the learning rate. A too-small $eta$ makes progress slow; a
too-large $eta$ can oscillate or diverge. For a convex quadratic objective, the
loss decreases geometrically when $eta$ is below the stability threshold.

= Three batch regimes

Given $m$ training examples, the loss is an average over examples. We can trade
accuracy of each gradient estimate against computation per update.

#table(
  columns: (auto, auto, 1.2fr),
  table.header([*Method*], [*Examples per update*], [*Behavior*]),
  [Full-batch GD], [$m$], [exact gradient, low noise, expensive per step],
  [Mini-batch SGD], [$B$ with $1 < B < m$], [noisy but stable, hardware-friendly],
  [SGD], [$1$], [very noisy gradient, cheap per step, poor vectorization],
)

For a mini-batch $cal(B)_t$ of size $B$, the update is

$ theta_(t+1) = theta_t - eta / B sum_(i in cal(B)_t) nabla_theta
  L_i(theta_t). $

Batch size, learning rate, momentum, and number of epochs are *hyperparameters*.
They are chosen by the user, not updated by the optimizer.

= Why mini-batches dominate

- *Data movement is expensive.* Modern processors multiply-add much faster than
  they move data from memory, so one-example updates leave hardware idle.
- *Matrix operations are efficient.* A batch turns many vector operations into
  a single matrix multiplication.
- *Gradient noise can help escape sharp minima.* Moderate randomness can improve
  exploration compared with a completely deterministic full-batch path.
- *Batch size 32-256* (often a power of two) is a common starting range, though
  the best size depends on the model, optimizer, and hardware.

#figure(
  image("figures/gradient-descent-convergence.svg", width: 86%),
  caption: [Training MSE over 25 epochs for full-batch, mini-batch (B=32), and
    single-example SGD on a synthetic linear regression problem.'],)

= Experiment

`../src/gradient_descent.py` fits one-feature linear regression with 256
synthetic examples. It runs 25 epochs for full-batch ($B=256$), mini-batch
($B=32$), and SGD ($B=1$).

#table(
  columns: (auto, auto, auto, auto),
  align: center,
  table.header([*Method*], [*Batch size*], [*Learning rate*], [*Final MSE*]),
  [Full batch], [256], [0.08], [0.109],
  [Mini-batch], [32], [0.08], [0.109],
  [SGD], [1], [0.02], [0.115],
)

The curves descend smoothly toward the same minimum; the single-example run
uses a smaller learning rate because each gradient is noisier and a large step
would overshoot. This illustrates the trade-off: per-example cost is lower for
SGD, but fewer epochs may be required for stable convergence with larger
batches.

= Practical considerations

- *Feature scaling*: if features have very different scales, gradients become
  ill-conditioned and the same learning rate can be too large for one direction
  and too small for another.
- *Learning-rate schedules*: decaying $eta$ over time reduces oscillation near
  the optimum.
- *Momentum and adaptive methods*: SGD with momentum, RMSProp, and Adam refine
  the basic update by smoothing gradients or adapting per-parameter step sizes.
- *Convergence vs generalization*: lower training loss does not always mean
  better test performance; see the overfitting report.

= Conclusion

Gradient descent converts optimization into repeated local updates. Full-batch,
mini-batch, and single-example variants differ in gradient noise and hardware
efficiency, not in the underlying idea. Mini-batch SGD is the practical default
because it combines vectorized computation with a useful amount of stochastic
noise.

= References

- I. Goodfellow, Y. Bengio, and A. Courville, *Deep Learning.* MIT Press,
  2016, chapter 8.
- Experiment code: `src/gradient_descent.py`; results:
  `src/gradient_descent_results.json`.
