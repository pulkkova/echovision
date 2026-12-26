function rb = mainlobe(pos, S)
%MAINLOBE Main-response boundary in k = f(u - v)/c along every ray: the same
%   region around k = 0 for every frequency and direction. B(-k) = B(k), so
%   half of the rays are computed and mirrored.
    th = ray_angles(S.ray_n);  h = th(1:end/2);
    rb = rays(@(k) acoustics.response_k(pos, k), [0 0], h, repmat(S.kray_max, numel(h), 1), ...
        S.k_step, 1, S.min_rise);
    rb = [rb; rb];
end
