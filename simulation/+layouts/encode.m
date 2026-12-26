function z = encode(F, x)
%ENCODE z in [0, 1]^n of parameters x of family F: the inverse of layouts.decode.
    z = (x - F.lo) ./ (F.hi - F.lo);
    g = F.logscale;
    z(g) = log(x(g) ./ F.lo(g)) ./ log(F.hi(g) ./ F.lo(g));
end
