function s = side1d(x, y, x_true, rise)
%SIDE1D Strongest side peak of a sampled power profile y(x) [dB re its main
%   peak nearest x_true]: the highest value outside the main response. As for
%   a map (3D), the main response ends on each side at the first local minimum
%   from which the profile rises again by more than rise * peak. NaN if none.
    [~, y0, i0] = measures.peak1d(x, y, x_true);  y = y(:);  out = false(size(y));
    for sg = [-1 1]
        ymin = y0;  imin = i0;  i = i0 + sg;
        while i >= 1 && i <= numel(y)
            if y(i) < ymin, ymin = y(i);  imin = i; end
            if y(i) > ymin + rise * y0
                if sg < 0, out(1:imin) = true; else, out(imin:end) = true; end
                break;
            end
            i = i + sg;
        end
    end
    if any(out), s = 10 * log10(max(y(out)) / y0); else, s = NaN; end
end
