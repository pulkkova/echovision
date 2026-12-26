function u = unit(s)
%UNIT Unit vectors in front (u_x >= 0) with direction cosines s (N x 2), N x 3.
    u = [sqrt(max(1 - s(:, 1).^2 - s(:, 2).^2, 0)), s];
end
