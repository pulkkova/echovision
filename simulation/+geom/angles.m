function [a, e] = angles(s)
%ANGLES Angles a, e [deg] of direction cosines s (N x 2), for directions in front.
    e = rad2deg(asin(s(:, 2)));
    a = rad2deg(atan2(s(:, 1), sqrt(max(1 - s(:, 1).^2 - s(:, 2).^2, 0))));
end
