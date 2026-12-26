function s = dircos(a, e)
%DIRCOS Direction cosines s = (u_y, u_z) = (cos e sin a, sin e) of angles a, e [deg], N x 2.
    a = deg2rad(a(:));  e = deg2rad(e(:));
    s = [cos(e) .* sin(a), sin(e)];
end
