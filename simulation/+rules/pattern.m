function [Q, q] = pattern(L)
%PATTERN Pattern measure of layout L (Step 1 F5).
%   q_m = (distance to the nearest microphone that is not a pattern
%   neighbour) / (distance to the second-nearest pattern neighbour, or the
%   only one). q_m >= 1: the microphones nearest to m lie along its pattern,
%   so the dots link along the pattern by proximity alone.
%   Q = share of microphones with q_m >= 1.
    D = hypot(L.pos(:, 1) - L.pos(:, 1)', L.pos(:, 2) - L.pos(:, 2)');
    D(logical(eye(size(D)))) = inf;
    Dp = D;  Dp(~L.nbr) = inf;  Dp = sort(Dp, 2);
    np = sum(L.nbr, 2);
    dpat = Dp(sub2ind(size(Dp), (1:size(D, 1))', max(1, min(2, np))));
    Dn = D;  Dn(L.nbr) = inf;
    q = min(Dn, [], 2) ./ dpat;
    q(np == 0) = 0;                                          % no pattern neighbour
    Q = mean(q >= 1);
end
