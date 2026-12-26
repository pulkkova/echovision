function circle(ctr, r, col, style)
%CIRCLE Circle of centre ctr and radius r [m], drawn in mm (style '-' unless given).
    if nargin < 4, style = '-'; end
    a = linspace(0, 2 * pi, 200);
    plot(1e3 * (ctr(1) + r * cos(a)), 1e3 * (ctr(2) + r * sin(a)), style, 'Color', col, 'LineWidth', 1.2);
end
