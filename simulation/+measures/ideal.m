function m = ideal(resp, s0, S)
%IDEAL Measures of a response (plan 3D) for the true direction s0.
%   m.peak_a, peak_e, peak   main peak (parabola-refined on the scan grid)
%   m.error                  direction error [deg]
%   m.rb, no_min             main-response boundary along every ray; rays without a minimum
%   m.unwanted, unwanted_a, unwanted_e   strongest unwanted peak [dB re main peak], NaN if none
%   m.width_h, width_v       -3 dB widths of the horizontal and vertical cut [deg]
%   m.map                    the response on the scan grid
    G = reshape(resp(S.grid_s), S.grid_n);
    % Main peak: the local maximum of the map nearest the true direction.
    pk = local_max(G);
    [ia, ie] = deal(ceil(find(pk) / S.grid_n(1)), mod(find(pk) - 1, S.grid_n(1)) + 1);
    u0 = geom.unit(s0);  uk = geom.direction(S.a(ia), S.e(ie));
    [~, k] = max(uk * u0');
    [a_pk, e_pk] = refine_peak(G, ie(k), ia(k), S);
    s_pk = geom.dircos(a_pk, e_pk);  P0 = resp(s_pk);
    m.peak_a = a_pk;  m.peak_e = e_pk;  m.peak = P0;
    m.error = acosd(min(1, geom.direction(a_pk, e_pk) * u0'));
    % Main response: rays from the peak, each to its first local minimum.
    th = ray_angles(S.ray_n);  n = [cos(th), sin(th)];
    tmax = arrayfun(@(i) disk_exit(s_pk, n(i, :)), (1:S.ray_n)');
    rb = rays(resp, s_pk, th, tmax, S.ray_step, P0, S.min_rise);
    m.no_min = sum(isinf(rb));
    % Strongest unwanted peak: highest value of the view samples outside the main response.
    sv = S.view_s;  ne = size(sv, 1) - sum(S.in_view);
    Gv = [G(S.in_view); resp(sv(end - ne + 1:end, :))];
    out = outside(sv - s_pk, rb);
    if any(out)
        [v, j] = max(Gv(out));  so = sv(out, :);
        m.unwanted = 10 * log10(v / P0);
        [m.unwanted_a, m.unwanted_e] = geom.angles(so(j, :));
    else
        m.unwanted = NaN;  m.unwanted_a = NaN;  m.unwanted_e = NaN;
    end
    m.width_h = measures.cut_width(resp, a_pk, e_pk, 'h', P0, S);
    m.width_v = measures.cut_width(resp, a_pk, e_pk, 'v', P0, S);
    m.map = G;  m.rb = rb;
end

function pk = local_max(G)
    % Grid points not below any of their 8 neighbours (edges: those present).
    Gp = -inf(size(G) + 2);  Gp(2:end-1, 2:end-1) = G;
    pk = true(size(G));
    for di = -1:1
        for dj = -1:1
            if di || dj
                pk = pk & G >= Gp((2:end-1) + di, (2:end-1) + dj);
            end
        end
    end
end

function [a, e] = refine_peak(G, i, j, S)
    % Parabola through the peak and its two neighbours, in a and in e.
    a = S.a(j);  e = S.e(i);
    if j > 1 && j < numel(S.a), a = a + S.step * vertex(G(i, j - 1), G(i, j), G(i, j + 1)); end
    if i > 1 && i < numel(S.e), e = e + S.step * vertex(G(i - 1, j), G(i, j), G(i + 1, j)); end
end

function d = vertex(l, c, r)
    den = l - 2 * c + r;
    if den < 0, d = max(-0.5, min(0.5, 0.5 * (l - r) / den)); else, d = 0; end
end

function t = disk_exit(s, n)
    % Distance along n from s to the edge of the unit disk (|s| = 1).
    b = s * n';  t = -b + sqrt(max(b^2 - (s * s' - 1), 0));
end
