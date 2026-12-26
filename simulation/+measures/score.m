function [sc, k, rb] = score(pos, G)
%SCORE Strongest unwanted peak [dB re main peak] over every frequency of the
%   band, every required source and every view direction: the highest B(k)
%   in the region G (measures.kgrid) outside the main response. B is computed
%   once on the grid and on the region outline; the main response is bounded
%   by rays read from the grid (bilinear interpolation).
%   sc: the peak [dB]; k: where it is; rb: the main-response boundary.
    B = acoustics.response_kgrid(pos, G.ky, G.kz);               % B(kz, ky)
    rb = rays(@(q) bilinear(B, G, q), [0 0], G.ray_th, repmat(G.R, numel(G.ray_th), 1), ...
        G.step, 1, G.min_rise);
    rb = [rb; rb];
    Bb = acoustics.response_k(pos, G.kb);                        % on the region outline
    use = beyond(G.rad, G.x, rb);  ub = beyond(G.rad_b, G.x_b, rb);
    if any(use) || any(ub)
        [v, j] = max([B(G.idx(use)); Bb(ub)]);  sc = 10 * log10(v);
        kk = [G.kk(use, :); G.kb(ub, :)];  k = kk(j, :);
    else
        sc = NaN;  k = [NaN NaN];
    end
end

function v = bilinear(B, G, q)
    % B at points q = (ky, kz >= 0) of the half-plane grid. Points past the
    % grid edge (beyond the ray end) are clamped; the rays discard them.
    fy = (q(:, 1) - G.ky(1)) / G.step + 1;  fz = q(:, 2) / G.step + 1;
    iy = min(max(floor(fy), 1), numel(G.ky) - 1);  iz = min(max(floor(fz), 1), numel(G.kz) - 1);
    wy = fy - iy;  wz = fz - iz;  nz = numel(G.kz);
    i00 = iz + (iy - 1) * nz;
    v = (1 - wz) .* ((1 - wy) .* B(i00) + wy .* B(i00 + nz)) ...
      + wz .* ((1 - wy) .* B(i00 + 1) + wy .* B(i00 + 1 + nz));
end
