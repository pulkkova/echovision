function w = width1d(x, y, x_true)
%WIDTH1D -3 dB width of a sampled power profile y(x) around its main peak nearest
%   x_true (linear interpolation between samples); NaN when unresolved. Range width.
    [~, y0, i0] = measures.peak1d(x, y, x_true);  x = x(:);  y = y(:);  half = y0 / 2;
    w = 0;
    for sg = [-1 1]
        i = i0;
        while true
            j = i + sg;
            if j < 1 || j > numel(y) || y(j) > y(i), w = NaN; return; end
            if y(j) <= half
                w = w + abs(x(i) + (half - y(i)) / (y(j) - y(i)) * (x(j) - x(i)) - x(i0));
                break;
            end
            i = j;
        end
    end
end
