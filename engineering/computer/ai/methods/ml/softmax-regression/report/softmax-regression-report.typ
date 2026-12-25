// Machine learning report: softmax regression.
// Leaf node: engineering/computer/ai/methods/ml/softmax-regression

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
  *How do we turn a linear model from predicting one number into predicting
  one of several classes, and why is cross-entropy the natural loss?*
]

Softmax regression is the multi-class generalization of logistic regression.
It maps an input vector to one score per class, turns those scores into a
probability distribution with the softmax function, and trains the weights by
minimizing cross-entropy loss.

= From regression to classification

For $K$ classes, let each class $k$ have a weight vector $bold(w)_k in RR^n$.
Given input $bold(x)$, the model computes $K$ logits:

$ z_k = bold(w)_k^top bold(x) + b_k, quad bold(z) in RR^K . $

The *softmax* function converts logits into non-negative probabilities that
sum to one:

$ hat(bold(y)) = op("softmax")(bold(z)), quad
  hat(y)_k = exp(z_k) / (sum_(j=1)^K exp(z_j)) . $

Notice that softmax is shift-invariant: adding the same constant to all logits
does not change the probabilities. In implementation, subtracting the maximum
logit before exponentiation avoids numerical overflow.

= One-hot targets and cross-entropy loss

For a training example with class label $y in {1, ..., K}$, encode the target as
a one-hot vector $bold(t)$ with $t_y = 1$ and other entries 0. The
*cross-entropy loss* for one example is

$ L = -sum_(k=1)^K t_k log hat(y)_k = -log hat(y)_y . $

Averaged over $m$ examples:

$ cal(L)(bold(W)) = -1/m sum_(i=1)^m sum_(k=1)^K t_k^((i)) log hat(y)_k^((i)) . $

Cross-entropy is the negative log-likelihood of the categorical distribution
$op("Categorical")(hat(bold(y)))$. It heavily penalizes confident wrong
predictions and has a clean gradient with respect to the logits:

$ (partial L)/(partial z_k) = hat(y)_k - t_k . $

For a linear layer with weights arranged in a matrix $bold(W) in RR^(n times K)$,
the gradient is

$ nabla_bold(W) cal(L) = 1/m bold(X)^top (hat(bold(Y)) - bold(T)) . $

This is the same outer-product form as linear regression with MSE, which is why
the two models share the same computational structure.

= Relation to a fully connected layer

Softmax regression is exactly a single fully connected layer followed by
softmax: every input feature connects to every class score, then the scores are
normalized. A deeper neural network replaces the raw input $bold(x)$ with a
learned hidden representation $bold(h)(bold(x))$ while keeping the final
softmax and cross-entropy.

#table(
  columns: (auto, auto, 1.2fr),
  table.header([*Model*], [*Output layer*], [*Typical loss*]),
  [Linear regression], [one real value], [MSE / L2],
  [Softmax regression], [$K$ class probabilities], [cross-entropy],
  [Neural classifier], [hidden layers + softmax], [cross-entropy],
)

= Experiment: synthetic three-class data

`../src/softmax_regression.py` generates 60 points from each of three
two-dimensional Gaussian distributions, adds a bias coordinate, and trains a
linear softmax classifier with gradient descent for 120 epochs at learning
rate 0.2.

#figure(
  image("figures/softmax-classification.svg", width: 76%),
  caption: [Softmax regression decision regions on the synthetic three-class
    dataset after 120 epochs of gradient descent.],
)

The fitted class weights produce linear decision boundaries because the logits
are linear in the inputs. The measured accuracy is approximately 0.99 and the
final mean cross-entropy is approximately 0.05 on the training data.

= Discussion and limitations

- *Linear boundaries.* Softmax regression can only draw linear boundaries in
  input space. Nonlinear data need polynomial features or hidden layers.
- *Calibration.* Softmax probabilities are not automatically well calibrated;
  temperature scaling or held-out calibration can be applied.
- *Class imbalance.* In imbalanced datasets, accuracy is misleading; per-class
  recall, precision, F1, or weighted cross-entropy may be needed.
- *Computational note.* For large $K$, the softmax denominator is expensive;
  hierarchical or sampled softmax approximations are used in extreme cases.

= Conclusion

Softmax regression converts a linear scoring function into a categorical
probability model. Softmax normalization, one-hot targets, cross-entropy loss,
and the simple gradient $(hat(bold(Y)) - bold(T))$ form the template for modern
classifiers, including the output layer of deep networks.

= References

- I. Goodfellow, Y. Bengio, and A. Courville, *Deep Learning.* MIT Press,
  2016, chapter 6 (feedforward networks) and chapter 9 (probability and
  cross-entropy).
- Experiment code: `src/softmax_regression.py`; results:
  `src/softmax_regression_results.json`.
