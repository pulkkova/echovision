function arrow(a, b, col)
%ARROW Arrow from point a to point b (axis units).
    quiver(a(1), a(2), b(1) - a(1), b(2) - a(2), 0, 'Color', col, 'LineWidth', 1.5, 'MaxHeadSize', 0.3);
end
