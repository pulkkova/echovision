function f = band(f1, f2, step)
%BAND Frequencies of a curve over [f1, f2]: both edges and equal ratios between,
%   at most step octaves apart.
    n = ceil(log2(f2 / f1) / step - 1e-12);
    f = f1 * (f2 / f1).^((0:n) / n);
end
