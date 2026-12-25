// Machine learning report: L1 and L2 loss functions.
// Leaf node: engineering/computer/ai/methods/ml/loss-functions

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
  *What does a loss function actually measure, and why do absolute error and
  squared error respond so differently to outliers and residuals?*
]

A loss function turns the prediction error into a number the learning algorithm
can minimize. For regression, let the residual be $r = y - hat(y)$. Two of the
most common choices are L1 loss (mean absolute error, MAE) and L2 loss (mean
squared error, MSE).

= L1 loss: absolute error

The L1 loss measures the absolute difference between prediction and target:

$ L_1(r) = |r|, quad cal(L)_"L1" = 1/m sum_(i=1)^m |hat(y)^((i)) - y^((i))| . $

Its gradient with respect to the residual is

$ (d L_1)/(d r) = cases(
  +1 & r > 0,
  -1 & r < 0,
  "undefined" & r = 0,
) $

The gradient has constant magnitude regardless of how large the residual is.
This makes L1 loss *robust to outliers*: a large error contributes linearly
rather than being squared. The cost is a non-smooth derivative at $r = 0$; in
practice optimizers use a subgradient such as $op("sign")(r)$.

A probabilistic interpretation: minimizing L1 loss corresponds to maximizing a
Laplace likelihood for the residual,

$ p(r) = 1/2 exp(-|r|), quad -log p(r) = |r| + "constant" . $

= L2 loss: squared error

The L2 loss is the squared difference, often written with a factor $1/2$:

$ L_2(r) = 1/2 r^2, quad cal(L)_"L2" = 1/m sum_(i=1)^m (hat(y)^((i)) - y^((i)))^2 . $

Its gradient grows with the residual:

$ (d L_2)/(d r) = r . $

This gives smooth, continuous optimization and penalizes large errors strongly.
It corresponds to a Gaussian likelihood,

$ p(r) = 1/sqrt(2 pi) exp(-r^2/2), quad -log p(r) = 1/2 r^2 + "constant" . $

The price is sensitivity to outliers: one very large residual can dominate the
mean because its loss grows quadratically.

#figure(
  image("figures/loss-comparison.svg", width: 100%),
  caption: [Left: L1 and L2 loss as functions of the residual. Right: their
    gradients. L1 has a constant gradient and a corner at zero; L2 has a
    gradient proportional to the residual.],
)

= Comparison

#table(
  columns: (auto, 1.1fr, 1.1fr),
  table.header([*Property*], [*L1 / MAE*], [*L2 / MSE*]),
  [Formula], [$|y - hat(y)|$], [$(y - hat(y))^2$ or $1/2 (y - hat(y))^2$],
  [Gradient], [$plus.minus 1$ except at 0], [$y - hat(y)$],
  [Outlier effect], [linear], [quadratic],
  [Smoothness], [non-smooth at 0], [smooth everywhere],
  [Likelihood model], [Laplace], [Gaussian],
  [Optimal constant fit], [median], [mean],
)

The last row gives an intuitive summary: minimizing squared error estimates the
mean of the targets, while minimizing absolute error estimates the median. For
a dataset with one extreme measurement, the mean moves strongly toward the
outlier and the median barely moves.

= Experiment: outlier sensitivity

`../src/loss_comparison.py` evaluates five residuals
$[-1, 1, -1, 1, 10]$:

#table(
  columns: (auto, auto),
  align: center,
  table.header([*Quantity*], [*Value*]),
  [Mean residual], [2.0],
  [Median residual], [1.0],
  [Mean L1 loss], [2.8],
  [Mean L2 loss], [10.4],
)

For the same data, the L2 loss is dominated by the single residual 10, while
the L1 loss grows only linearly. This does not make one loss universally
better: if large errors are real and costly, L2 may be preferred; if data
contain corrupted measurements, L1 or a robust loss may be preferred.

= Discussion

- *Scale matters.* Squared error has units squared. In optimization, scaling
  residuals by a constant scales L2 loss and gradient by the square and linearly
  respectively; this interacts with learning rate choice.
- *Regression and classification.* MSE is natural for regression; for
  classification, cross-entropy (negative log-likelihood of a categorical
  distribution) is usually better behaved than applying squared error to
  probabilities.
- *Huber loss* combines both ideas: quadratic near zero, linear for large
  residuals.

= Conclusion

L1 and L2 losses encode different assumptions about noise and different
sensitivity to outliers. L2 is smooth and Gaussian-motivated; L1 is robust and
Laplace-motivated. Choosing a loss is therefore a modeling decision, not just
an implementation detail.

= References

- I. Goodfellow, Y. Bengio, and A. Courville, *Deep Learning.* MIT Press,
  2016, chapter 5 (maximum likelihood and loss functions).
- Reproducible experiment: `src/loss_comparison.py` and
  `src/loss_comparison_results.json`.
