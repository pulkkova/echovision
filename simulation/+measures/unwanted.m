function [u, a, e] = unwanted(pos, f, s0, rb, S)
%UNWANTED Strongest unwanted peak [dB re main peak] in the view for the true
%   direction s0 at frequency f, from B(k) at k = f(s0 - v)/c for the view
%   samples v, outside the main-response boundary rb (measures.mainlobe).
    sv = S.view_s;
    k  = (f / S.c) * (s0 - sv);
    B  = acoustics.response_k(pos, k);
    out = outside(k, rb);
    if any(out)
        [v, j] = max(B(out));  u = 10 * log10(v);
        so = sv(out, :);  [a, e] = geom.angles(so(j, :));
    else
        u = NaN;  a = NaN;  e = NaN;
    end
end
