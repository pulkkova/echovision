function A = performance(pos, E)
%PERFORMANCE Widths against their limits; when they pass, the strongest unwanted
%   peak of each mode and the score. They depend on the positions only, not
%   on the rotation.
%   A.width, peak, margin, open (rays without a minimum) per mode; A.score;
%   A.violation (0 when every limit is met).
    nm = numel(E.mode);
    A.width = NaN(nm, 1);  A.peak = NaN(nm, 1);  A.margin = NaN(nm, 1);  A.open = zeros(nm, 1);  A.score = NaN;
    viol = 0;
    for i = 1:nm
        [wh, wv] = measures.widths(pos, E.width_f(i), E.width_s, E.S);
        w = [wh; wv];  w(isnan(w)) = 180;          % unresolved counts as 180 deg
        A.width(i) = max(w);
        viol = viol + max(A.width(i) - E.width_max(i), 0);
    end
    if viol == 0
        for i = 1:nm
            if i > 1 && E.f_top(i) == E.f_top(i - 1)
                A.peak(i) = A.peak(i - 1);  A.open(i) = A.open(i - 1);   % same region: same value
            else
                [A.peak(i), ~, rb] = measures.score(pos, E.G(i));
                A.open(i) = sum(isinf(rb));
            end
            A.margin(i) = A.peak(i) - E.limit(i);
        end
        A.score = max(A.margin);
        viol = viol + sum(A.open);
    end
    A.violation = viol;
end
