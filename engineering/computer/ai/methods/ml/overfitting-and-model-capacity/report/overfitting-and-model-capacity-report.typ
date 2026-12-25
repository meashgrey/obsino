// Machine learning report: overfitting, underfitting, and model capacity.
// Leaf node: engineering/computer/ai/methods/ml/overfitting-and-model-capacity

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
  *Why is lowering training error not enough, and how does model capacity
  decide whether a model underfits, generalizes, or overfits?*
]

Machine learning is not just optimization. An optimizer minimizes error on the
examples it sees; a learning algorithm must perform well on new examples drawn
from the same underlying process. The gap between these two goals is the
central problem of generalization.

= Training error and generalization error

For a model $f$ and a loss $L$, the *training error* is the average loss on the
training set:

$ cal(L)_"train" = 1/m sum_(i=1)^m L(f(bold(x)^((i))), y^((i))). $

The *generalization error* (or test error) is the expected loss on a new,
unseen example:

$ cal(L)_"test" = bb(E)_(bold(x), y ~ p_"data") [L(f(bold(x)), y)]. $

Because we cannot see the whole distribution, we approximate the expectation
with a held-out test set that was not used for training.

== The i.i.d. assumption

To reason about generalization we usually assume examples are:

- *independent*: one example does not change another;
- *identically distributed*: training and test sets come from the same
  distribution $p_"data"$.

Under these assumptions, for a fixed model the expected training and test
errors match. In practice they differ because the trained model has been chosen
to fit the particular training sample, not because the underlying distribution
changed.

= Capacity and hypothesis space

The *capacity* of a model is its ability to fit a wide variety of functions.
It is controlled by the *hypothesis space* and by the number of parameters. A
linear model with one input has low capacity; a degree-15 polynomial can wiggle
many times and has high capacity.

#table(
  columns: (auto, 1.2fr, 1.2fr),
  table.header([*Regime*], [*Training error*], [*Test error*]),
  [Underfitting], [high], [high],
  [Balanced capacity], [low / moderate], [low],
  [Overfitting], [very low], [high],
)

- *Underfitting*: the model cannot represent the true pattern, so training and
  test error are both high.
- *Overfitting*: the model memorizes noise and idiosyncrasies of the training
  set, so training error is very low but test error rises.
- The goal is the capacity that matches the true complexity of the task and the
  amount of training data available.

= Experiment: polynomials of different degree

`../src/polynomial_capacity.py` samples 14 noisy points from
$y = 1.5 sin(1.6 x) + 0.3 x$ and fits degree 1, 3, and 15 polynomials.

#figure(
  image("figures/polynomial-capacity.svg", width: 100%),
  caption: [Left: a degree-1 line underfits the curved true function. Middle: a
    degree-3 polynomial captures the trend. Right: a degree-15 polynomial
    passes near every training point but oscillates wildly between them.],
)

#table(
  columns: (auto, auto, auto),
  align: center,
  table.header([*Polynomial degree*], [*Training MSE*], [*Test MSE*]),
  [1], [0.260], [0.203],
  [3], [0.126], [0.021],
  [15], [0.000], [473.307],
)

The degree-15 polynomial has the lowest training error yet the worst test error.
The experiment illustrates why model selection must evaluate unseen data rather
than training loss alone.

= Data, capacity, and regularization

Increasing dataset size typically reduces the variance of the fitted model and
makes overfitting less severe. When more data are unavailable, several methods
control capacity:

- *Explicit capacity reduction*: fewer features, smaller networks, lower-degree
  polynomials.
- *Regularization*: add a penalty such as $lambda ‖bold(w)‖_2^2$ to the loss,
  shrinking parameters toward zero.
- *Early stopping*: stop iterative training before the model overfits the noise.
- *Cross-validation*: average validation error over multiple train/validation
  splits to get a more reliable estimate.

Regularization adds bias to the estimator, trading a small increase in training
error for a reduction in variance and often a reduction in test error.

= Discussion: bias-variance view

The expected test error can be viewed as bias squared plus variance plus
irreducible noise:

$ bb(E)[(y - hat(f)(bold(x)))^2] = "bias"^2 + "variance" + sigma^2 . $

Low-capacity models tend to have high bias; high-capacity models tend to have
high variance because small changes in the training sample change the fitted
function substantially. A balanced model reduces both. The exact trade-off is
problem-dependent and must be measured on held-out data.

= Conclusion

Training error measures fit; generalization error measures learning. Capacity
controls how flexible the hypothesis space is, and underfitting and overfitting
are the two failure modes at its extremes. The polynomial experiment shows the
same pattern in a concrete, reproducible setting: increasing capacity lowers
training error but can dramatically worsen test error.

= References

- I. Goodfellow, Y. Bengio, and A. Courville, *Deep Learning.* MIT Press,
  2016, chapter 5.
- Experiment code: `src/polynomial_capacity.py`; metrics:
  `src/polynomial_capacity_results.json`.
