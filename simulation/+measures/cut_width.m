function w = cut_width(resp, a, e, dirn, P0, S)
%CUT_WIDTH -3 dB width [deg] of the horizontal ('h') or vertical ('v') cut through
%   (a, e): the first half-power crossing on each side, bracketed by steps of
%   S.cut_step and found by bisection to S.cut_tol. NaN (unresolved) when the
%   cut rises again or ends before it crosses.
    if dirn == 'h', pt = @(t) geom.dircos(a + t, e + 0 * t); lim = [-90 90] - a;
    else,           pt = @(t) geom.dircos(a + 0 * t, e + t); lim = [-90 90] - e;
    end
    x = zeros(1, 2);
    for side = 1:2
        sg = 2 * side - 3;  tend = abs(lim(side));
        x(side) = half_crossing(@(t) resp(pt(sg * t)), P0, S.cut_step, tend, S.cut_tol);
    end
    w = sum(x);
end

function x = half_crossing(g, P0, h, tend, tol)
    half = P0 / 2;  t0 = 0;  y0 = P0;  x = NaN;
    while t0 < tend
        t = min(t0 + h * (1:40)', tend);  y = g(t);
        k = find(y <= half, 1);
        r = find(diff([y0; y]) > 1e-9 * P0, 1);           % rises before crossing
        if ~isempty(r) && (isempty(k) || r < k), return; end
        if ~isempty(k)
            % Bisection inside the bracketing step, then linear interpolation.
            tv = [t0; t];  yv = [y0; y];
            lo = tv(k);  hi = tv(k + 1);  ylo = yv(k);  yhi = yv(k + 1);
            while hi - lo > tol
                mid = (lo + hi) / 2;  ym = g(mid);
                if ym > half, lo = mid; ylo = ym; else, hi = mid; yhi = ym; end
            end
            x = lo + (half - ylo) / (yhi - ylo) * (hi - lo);
            return;
        end
        if t(end) >= tend, return; end
        t0 = t(end);  y0 = y(end);
    end
end
