function u = direction(a, e)
%DIRECTION Unit vectors u = (cos e cos a, cos e sin a, sin e) of angles a, e [deg], N x 3.
    a = deg2rad(a(:));  e = deg2rad(e(:));
    u = [cos(e) .* cos(a), cos(e) .* sin(a), sin(e)];
end
