function th = ray_angles(nr)
%RAY_ANGLES Angles of nr equally spaced rays from 0 [rad], nr x 1.
    th = 2 * pi * (0:nr - 1)' / nr;
end
