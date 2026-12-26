% +SEARCH Design evaluation and the search (plan 3E, 3F).
%
%   Objective: a design that meets every rule and limit scores its worst
%   margin (strongest unwanted peak minus the Step 1 limit, over both modes)
%   [dB]. Any other design scores 100 plus its total violation, so it ranks
%   behind every design that meets them. A design whose main response does
%   not end along some ray (no minimum) cannot be measured and fails.
%   The search is deterministic: the same inputs give the same result.
%
%   E = search.context(p, S, o)        evaluation context for upper-frequency option o
%   A = search.performance(pos, E)     widths, unwanted peaks and score of 64 positions
%   D = search.evaluate(L, E, A)       rules, performance and objective of a layout
%   R = search.optimise(F, E, opt, fix)   Halton sample, then refine the best of every rotation
%   Z = search.halton(N, n)            first N points of the n-dimensional Halton sequence
