function G = kgrid(p, f_top, S)
%KGRID Region of k reached by every required condition, on a grid and its outline.
%   Every source direction in front (Step 1 V2), every view direction and
%   every frequency up to f_top: k = f(u - v)/c with |u| <= 1, v in the view.
%   The set grows with f, so the union over the band is the set at f_top:
%   (f_top/c) times the view, mirrored, widened by the unit disk. B(-k) = B(k)
%   and the region is symmetric too, so the half plane kz >= 0 is enough.
    ve = -S.V.edge_s;                                        % mirrored view outline
    R  = (f_top / S.c) * (1 + max(hypot(ve(:, 1), ve(:, 2))));
    n  = ceil(R / S.k_step);
    G.ky = (-n:n) * S.k_step;  G.kz = (0:n) * S.k_step;  G.step = S.k_step;
    [KY, KZ] = meshgrid(G.ky, G.kz);
    w = [KY(:), KZ(:)] * S.c / f_top;                        % in direction cosines
    in = inpolygon(w(:, 1), w(:, 2), ve(:, 1), ve(:, 2));
    in(~in) = dist_poly(w(~in, :), ve) <= 1;
    G.region = reshape(in, size(KY));
    G.f_top = f_top;  G.R = R;
    G.idx = find(G.region);                                  % grid points used
    G.kk  = [KY(G.idx), KZ(G.idx)];
    [G.rad, G.x] = polar_index(G.kk, S.ray_n);
    % Region outline (kz >= 0) at the same step, so a maximum on the edge of
    % the region is sampled like one inside: along each angle, the radius at
    % distance 1 from the mirrored view, by bisection.
    phi = linspace(0, pi, ceil(pi * R / S.k_step) + 1)';  nd = [cos(phi), sin(phi)];
    dist = @(w) dist_poly(w, ve) .* ~inpolygon(w(:, 1), w(:, 2), ve(:, 1), ve(:, 2));
    lo = zeros(size(phi));  hi = repmat(R * S.c / f_top, size(phi));
    for it = 1:50
        mid = (lo + hi) / 2;  inr = dist(mid .* nd) <= 1;
        lo(inr) = mid(inr);  hi(~inr) = mid(~inr);
    end
    G.kb = (f_top / S.c) * lo .* nd;
    [G.rad_b, G.x_b] = polar_index(G.kb, S.ray_n);
    G.ray_th = ray_angles(S.ray_n);  G.ray_th = G.ray_th(1:end/2);  G.min_rise = S.min_rise;
end

function d = dist_poly(w, ve)
    % Distance from points w to the closed polyline ve.
    a = ve;  b = circshift(ve, -1);  d = inf(size(w, 1), 1);
    for i = 1:size(a, 1)
        ab = b(i, :) - a(i, :);
        t  = min(max(((w - a(i, :)) * ab') / (ab * ab'), 0), 1);
        d  = min(d, hypot(w(:, 1) - a(i, 1) - t * ab(1), w(:, 2) - a(i, 2) - t * ab(2)));
    end
end
