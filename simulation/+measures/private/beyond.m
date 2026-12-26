function out = beyond(rad, x, rb)
%BEYOND True where radius rad at fractional ray index x lies beyond the
%   main-response boundary rb, interpolated linearly between neighbouring rays.
    nr = numel(rb);  i0 = floor(x);  w = x - i0;
    r0 = rb(mod(i0, nr) + 1);  r1 = rb(mod(i0 + 1, nr) + 1);
    r  = (1 - w) .* r0 + w .* r1;  r(isinf(r0) | isinf(r1)) = inf;
    out = rad > r;
end
