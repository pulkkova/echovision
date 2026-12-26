function cells(L, p, q)
%CELLS Cell outlines (courtyards) and sound ports of layout L, in mm. With the
%   pattern ratios q (rules.pattern), cells are filled grey (q >= 1) or orange (q < 1).
    C = rules.corners(L, p);
    for m = 1:size(C, 1)
        xy = 1e3 * squeeze(C(m, [1 2 3 4 1], :));
        if nargin < 3
            plot(xy(:, 1), xy(:, 2), '-', 'Color', [0 0.45 0.74], 'LineWidth', 0.8);
        elseif q(m) >= 1
            fill(xy(:, 1), xy(:, 2), [0.55 0.55 0.55], 'EdgeColor', [0.3 0.3 0.3]);
        else
            fill(xy(:, 1), xy(:, 2), [0.85 0.33 0.10], 'EdgeColor', [0.6 0.2 0.05]);
        end
    end
    plot(1e3 * L.pos(:, 1), 1e3 * L.pos(:, 2), 'k.', 'MarkerSize', 6);
end
