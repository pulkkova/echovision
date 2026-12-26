function S = settings(p)
%SETTINGS Scan grid, view, view samples, rays and cut settings of every measure.
    S.c = p.c;  S.V = geom.camera_view(p);
    S.step = p.method.scan_step;
    S.a = -90:S.step:90;  S.e = -90:S.step:90;            % front hemisphere
    [A, E] = meshgrid(S.a, S.e);
    S.grid_s = geom.dircos(A(:), E(:));
    S.grid_n = size(A);
    S.in_view = S.V.inside(S.grid_s);
    % View samples: the grid points inside the view and its outline at the
    % same step, so a maximum on the view edge is sampled like one inside.
    e = S.V.edge_s([1:end 1], :);  d = [0; cumsum(hypot(diff(e(:, 1)), diff(e(:, 2))))];
    t = linspace(0, d(end), ceil(d(end) / deg2rad(S.step)) + 1)';
    S.view_s = [S.grid_s(S.in_view, :); interp1(d, e, t(1:end - 1))];
    S.ray_n = p.method.ray_n;  S.ray_step = p.method.ray_step;
    S.k_step = p.method.k_step;
    S.kray_max = 2 * max(p.req.f_upper) / p.c;            % |u - v| <= 2
    S.cut_step = p.method.cut_step;  S.cut_tol = p.method.cut_tol;
    S.min_rise = p.method.min_rise;
    S.width_s = S.V.pos_s;                                % width sources: the standard positions
end
