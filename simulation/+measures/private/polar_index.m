function [rad, x] = polar_index(d, nr)
%POLAR_INDEX Radius and fractional ray index (0 .. nr) of offsets d (N x 2).
    rad = hypot(d(:, 1), d(:, 2));
    x   = mod(atan2(d(:, 2), d(:, 1)), 2 * pi) / (2 * pi) * nr;
end
