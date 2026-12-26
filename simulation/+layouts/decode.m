function x = decode(F, z)
%DECODE Parameters x of family F from z in [0, 1]^n (linear or log scale per parameter).
    z = min(max(z(:)', 0), 1);
    x = F.lo + z .* (F.hi - F.lo);
    g = F.logscale;
    x(g) = F.lo(g) .* (F.hi(g) ./ F.lo(g)).^z(g);
end
