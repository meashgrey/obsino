// Machine learning report: linear regression.
// Leaf node: engineering/computer/ai/methods/ml/linear-regression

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
  *How does a machine learning model learn a linear relationship from data,
  why does the squared-error objective have a closed-form solution, and what
  changes when we optimize it with gradient descent instead?*
]

Linear regression is the simplest complete supervised learning model. It has
an explicit hypothesis, a differentiable loss, a closed-form optimum, and an
iterative optimizer that generalizes directly to neural networks. This report
connects the learning-problem vocabulary (task, experience, performance) to the
mathematics and to a small reproducible experiment.

= The learning problem

Following the standard machine-learning framing, a learning algorithm improves
its performance $P$ on a task $T$ with experience $E$.

#table(
  columns: (auto, 1.4fr),
  table.header([*Component*], [*Linear regression*]),
  [Task $T$], [predict a real-valued target $y$ from a feature vector $bold(x) in RR^n$],
  [Experience $E$], [a training set of input-output pairs $(bold(x)^((i)), y^((i)))$],
  [Performance $P$], [small mean squared error on unseen test examples],
)

A dataset with $m$ examples is written as a *design matrix* $bold(X) in RR^(m times n)$
whose rows are examples and whose columns are features. The target vector is
$bold(y) in RR^m$.

= Hypothesis space and model

The *hypothesis space* is the set of functions the learning algorithm may
choose from. For linear regression it is the set of affine functions

$ hat(y) = bold(w)^top bold(x) + b, $

where $bold(w) in RR^n$ is the weight vector and $b in RR$ is the bias. These
are the model parameters. Adding a constant feature $x_0 = 1$ absorbs the bias
into the vector notation:

$ hat(y) = theta^top bold(x), quad theta = (b, w_1, ..., w_n)^top . $

The model is linear in its parameters, not necessarily one-dimensional in its
inputs. It can describe a plane in two input dimensions or a hyperplane in
higher dimensions, but it cannot bend its decision surface.

= Loss function and the normal equation

The *mean squared error* (MSE) on a training set is

$ cal(L)(theta) = 1/m sum_(i=1)^m (hat(y)^((i)) - y^((i)))^2
  = 1/m ‖bold(X) theta - bold(y)‖_2^2 . $

Its factor $1/2$ form is the L2 loss used in many derivations. Because the
squared error is a convex quadratic in $theta$, the optimum is where the gradient
vanishes:

$ & nabla_theta cal(L)(theta) = 2/m bold(X)^top (bold(X) theta - bold(y)) = 0, \
  & => bold(X)^top bold(X) theta = bold(X)^top bold(y), \
  & => theta = (bold(X)^top bold(X))^(-1) bold(X)^top bold(y). $

This is the *normal equation*. When $bold(X)^top bold(X)$ is invertible, it gives
the exact minimizer in one step. Numerical implementations often solve the
linear system with a factorization or use the Moore-Penrose pseudoinverse when
columns are dependent.

= Optimization by gradient descent

When the normal equation is too expensive or the model has no closed form, we
update the parameters by moving opposite the gradient:

$ theta_(t+1) = theta_t - eta nabla_theta cal(L)(theta_t), $

where $eta > 0$ is the *learning rate*. The full-batch gradient uses all $m$
examples, which is accurate but may be slow. *Stochastic gradient descent*
(SGD) uses one example at a time; *mini-batch SGD* uses a random batch
$cal(B)_t$ of size $B$:

$ theta_(t+1) = theta_t - eta (2/B) bold(X)_(cal(B)_t)^top
  (bold(X)_(cal(B)_t) theta_t - bold(y)_(cal(B)_t)). $

Batch size, learning rate, and number of epochs are *hyperparameters* chosen by
the developer rather than learned from the training objective. A batch size
between roughly 32 and 256 (often a power of two) is a common starting point
because it balances stable gradients with hardware efficiency.

= Experiment: closed form versus mini-batch SGD

The script `../src/linear_regression.py` generates 120 noisy points from
$y = 0.6 + 1.7 x + epsilon$ with $epsilon ~ cal(N)(0, 0.25^2)$. It solves the
normal equation and then runs 60 epochs of mini-batch SGD with batch size 8 and
learning rate 0.05.

#figure(
  image("figures/linear-regression-fit.svg", width: 88%),
  caption: [Synthetic linear regression data with the closed-form normal
    equation fit and the mini-batch SGD fit after 60 epochs.],
)

#table(
  columns: (auto, auto, auto, auto),
  align: center,
  table.header([*Method*], [*Bias*], [*Slope*], [*Training MSE*]),
  [True generating line], [0.600], [1.700], [-],
  [Normal equation], [0.638], [1.690], [0.077],
  [Mini-batch SGD], [0.631], [1.685], [0.077],
)

Both optimizers recover the true trend closely. The small remaining difference
comes from noise in the finite sample, not from the optimization method.

= Discussion and limitations

- *Interpretability.* The weights say how much each feature changes the
  prediction. Scaling features changes the meaning and conditioning of weights.
- *Collinearity.* If two features are nearly dependent, $bold(X)^top bold(X)$
  becomes ill-conditioned and the solution is unstable. Regularization or
  feature removal is needed.
- *Hypothesis-space limit.* Linear regression cannot represent interactions or
  curvature without engineered features or a nonlinear model. Adding polynomial
  features expands the hypothesis space but can overfit.
- *Evaluation.* A low training error does not prove good generalization. The
  next report studies overfitting and model capacity.

= Conclusion

Linear regression combines a clear hypothesis space, a convex squared-error
loss, an exact normal-equation solution, and the same gradient-descent update
used by larger models. Its derivation introduces the vocabulary of
supervised learning - task, experience, performance, parameters, loss, and
hyperparameters - and provides a baseline for polynomial, softmax, and neural
models.

= References

- I. Goodfellow, Y. Bengio, and A. Courville, *Deep Learning.* MIT Press,
  2016, chapters 5 and 8.
- Experiment code and reproducible metrics: `src/linear_regression.py` and
  `src/linear_regression_results.json`.
