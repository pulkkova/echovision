function e = panel_echo(src, rcv, ctr, tilt, side, f, c, step)
%PANEL_ECHO Echo pressure at rcv from a rigid square panel (Kirchhoff), for a
%   point source at src with unit pressure at 1 m, at frequencies f [Hz]. The
%   panel of side [m], centred at ctr, faces the array centre and is turned
%   by tilt [deg] about the vertical axis; it is integrated on a grid of step [m].
    n0 = -ctr / norm(ctr);                               % facing the array
    t  = deg2rad(tilt);  Rz = [cos(t) -sin(t) 0; sin(t) cos(t) 0; 0 0 1];
    nr = (Rz * n0(:))';
    w  = [0 0 1] - nr(3) * nr;  w = w / norm(w);  v = cross(nr, w);   % panel axes
    g  = (-side / 2 + step / 2):step:(side / 2);
    [U, W] = meshgrid(g, g);
    P  = ctr + U(:) * v + W(:) * w;
    r1 = vecnorm(P - src, 2, 2);  d2 = rcv - P;  r2 = vecnorm(d2, 2, 2);
    cb = abs(d2 * nr') ./ r2;                            % obliquity toward the receiver
    e  = zeros(size(f));
    for i = 1:numel(f)
        k = 2 * pi * f(i) / c;
        e(i) = abs(k / (2 * pi) * sum(exp(-1j * k * (r1 + r2)) ./ (r1 .* r2) .* cb) * step^2);
    end
end
