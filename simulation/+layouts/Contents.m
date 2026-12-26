% +LAYOUTS The six layout families: parameters -> 64 positions and rotations (plan 3B).
%
%   Microphones sit on a simple shape, spaced along it by one law, the same
%   in every family:  x(t) = a + (b - a) S(t),  t in [0, 1], with
%     S(t) = (g^t - 1) / (g - 1)   (S(t) = t for g = 1).
%   g is the spacing growth: the spacing at the outer end is g times the
%   spacing at the inner end; g in [1, 4].
%
%   C = layouts.catalog()            family names, labels, integer values, rotations
%   F = layouts.define(name, n_int, p)   parameter names and ranges of a family
%   x = layouts.decode(F, z)         parameters from z in [0, 1]^n
%   z = layouts.encode(F, x)         the inverse of decode
%   L = layouts.make(F, x, rot)      layout: L.pos [m], L.rot [rad], L.nbr, L.sym
%   L = layouts.rotate(L, rot)       the same layout with another rotation
%   err = layouts.symmetry(L)        largest error of the declared symmetry [m]
