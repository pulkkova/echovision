function [x0, y0, i0] = peak1d(x, y, x_true)
%PEAK1D Local maximum of a profile y(x) nearest the true value x_true: position,
%   value and index (distance error = x0 - x_true).
    y = y(:);  x = x(:);
    pk = find([y(1) >= y(2); y(2:end-1) >= y(1:end-2) & y(2:end-1) >= y(3:end); y(end) >= y(end-1)]);
    [~, j] = min(abs(x(pk) - x_true));  i0 = pk(j);  x0 = x(i0);  y0 = y(i0);
end
