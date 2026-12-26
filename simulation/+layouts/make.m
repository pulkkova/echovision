function L = make(F, x, rot)
%MAKE Layout of family F with parameters x and rotation rot.
%   L.pos      sound-port positions (y, z) [m], 64 x 2
%   L.rot      rotation of every microphone [rad] (layouts.rotate)
%   L.nbr      pattern neighbours, 64 x 64 logical
%   L.sym      declared symmetry: 'mirror', 'rotation', 'rings' or 'none'
%   L.tangent  direction of the family's curve at every microphone [rad]
%   Every spacing follows the law of +layouts/Contents.m (function spread).
    N = F.n_mics;
    v = cell2struct(num2cell(x), F.names, 2);
    switch F.name
        case 'grid_sep'
            ny = F.n_int;  nz = N / ny;
            [Y, Z] = meshgrid(axis_law(v.y_in, v.y_out, v.y_g, ny), axis_law(v.z_in, v.z_out, v.z_g, nz));
            pos = [Y(:), Z(:)];  tng = zeros(N, 1);
            nbr = grid_nbr(nz, ny);  sym = 'mirror';
        case 'grid_rc'
            ny = F.n_int;  nz = N / ny;
            Y = zeros(nz, ny);  Z = zeros(nz, ny);
            for i = 1:nz                                  % row i: its own horizontal law
                w = half_index(i, nz);
                Y(i, :) = axis_law(v.y_in, v.y_out * v.y_bow^w, lerp_log(v.y_g_c, v.y_g_e, w), ny);
            end
            for j = 1:ny                                  % column j: its own vertical law
                w = half_index(j, ny);
                Z(:, j) = axis_law(v.z_in, v.z_out * v.z_bow^w, lerp_log(v.z_g_c, v.z_g_e, w), nz);
            end
            pos = [Y(:), Z(:)];  tng = zeros(N, 1);
            nbr = grid_nbr(nz, ny);  sym = 'mirror';
        case 'rings'
            nr = F.n_int;  t = linspace(0, 1, nr)';
            R  = spread(v.r_in, v.r_out, v.g, t);
            n  = ring_counts(R .* v.g.^(-t), N);          % radius / local ring gap
            tw = (0:nr - 1)' * v.twist * 2 * pi ./ n(:);
            pos = zeros(N, 2);  tng = zeros(N, 1);  nbr = false(N);  k0 = 0;
            for k = 1:nr
                th = v.theta0 + tw(k) + 2 * pi * (0:n(k) - 1)' / n(k);
                idx = k0 + (1:n(k));
                pos(idx, :) = R(k) * [cos(th), sin(th)];  tng(idx) = th + pi / 2;
                nbr(sub2ind([N N], idx, circshift(idx, 1))) = true;
                k0 = k0 + n(k);
            end
            nbr = nbr | nbr';  sym = 'rings';
        case {'spiral1', 'spiralN'}
            na = F.n_int;  m = N / na;
            [P0, T0] = spiral_arm(v, m);
            pos = zeros(N, 2);  tng = zeros(N, 1);  nbr = false(N);
            for k = 1:na
                b = 2 * pi * (k - 1) / na;  Rk = [cos(b) -sin(b); sin(b) cos(b)];
                idx = (k - 1) * m + (1:m);
                pos(idx, :) = P0 * Rk';  tng(idx) = T0 + b;
                nbr(sub2ind([N N], idx(1:end-1), idx(2:end))) = true;
            end
            nbr = nbr | nbr';
            if na == 1, sym = 'none'; else, sym = 'rotation'; end
        case 'sunflower'
            t  = linspace(0, 1, N)';  ga = pi * (3 - sqrt(5));   % golden angle
            R  = sqrt(spread(v.r_in^2, v.r_out^2, v.g, t));      % g = 1: equal area per microphone
            th = v.theta0 + (0:N - 1)' * ga;
            pos = R .* [cos(th), sin(th)];  tng = th + pi / 2;
            nbr = sunflower_nbr(pos);  sym = 'none';
    end
    L.family = F.name;  L.n_int = F.n_int;  L.x = x;
    L.pos = pos;  L.nbr = nbr;  L.sym = sym;  L.tangent = angle(exp(1j * tng));
    L = layouts.rotate(L, rot);
end

function x = spread(a, b, g, t)
    % a + (b - a) S(t): the spacing law of every family.
    if abs(g - 1) < 1e-12, S = t; else, S = (g.^t - 1) / (g - 1); end
    x = a + (b - a) * S;
end

function [P, T] = spiral_arm(v, m)
    % Arm: radius r(u) = spread(r_in, r_out, g, u) at angle theta0 + 2 pi turns u,
    % u in [0, 1]. The m microphones sit at arc-length shares spread(0, 1, g, t)
    % of the arm, t = 0 .. 1 in equal steps. One g grows the gap between turns
    % and the step along the arm together, so the arm looks alike at every
    % radius; g = 1 is an even gap and equal steps.
    u  = linspace(0, 1, 4001)';  Phi = 2 * pi * v.turns;
    r  = spread(v.r_in, v.r_out, v.g, u);
    xy = r .* [cos(Phi * u), sin(Phi * u)];
    s  = [0; cumsum(hypot(diff(xy(:, 1)), diff(xy(:, 2))))];  s = s / s(end);
    ui = interp1(s, u, spread(0, 1, v.g, linspace(0, 1, m)'));
    ri = interp1(u, r, ui);  dr = interp1(u, gradient(r, u), ui);
    th = v.theta0 + Phi * ui;
    P  = ri .* [cos(th), sin(th)];
    T  = atan2(dr .* sin(th) + ri * Phi .* cos(th), dr .* cos(th) - ri * Phi .* sin(th));
end

function x = axis_law(x_in, x_out, g, n)
    % Positions of n points on one axis, mirrored about 0: the half axis
    % follows spread(x_in, x_out, g, t), t = 0 .. 1 in equal steps.
    h = n / 2;  t = linspace(0, 1, h)';
    if h == 1, t = 0; end
    xh = spread(x_in, x_out, g, t);
    x = [-flipud(xh); xh];
end

function w = half_index(i, n)
    % Distance of index i from the centre of 1..n, scaled to [0, 1].
    h = n / 2;  k = abs(i - (n + 1) / 2) + 0.5;      % 1 .. h
    if h == 1, w = 0; else, w = (k - 1) / (h - 1); end
end

function y = lerp_log(a, b, w)
    % From a at w = 0 to b at w = 1 at an even ratio.
    y = a * (b / a)^w;
end

function n = ring_counts(w, N)
    % Microphones per ring in proportion to w = radius / local ring gap, so the
    % spacing around a ring grows with the gap between rings (the same on every
    % ring for g = 1); at least 3, summing to N (largest remainder).
    w = w(:)';  q = N * w / sum(w);
    n = max(3, floor(q));
    while sum(n) ~= N
        r = q - n;
        if sum(n) < N
            [~, k] = max(r);  n(k) = n(k) + 1;
        else
            r(n <= 3) = inf;  [~, k] = min(r);  n(k) = n(k) - 1;
        end
        q(k) = n(k);                                   % used once
    end
end

function nbr = grid_nbr(nz, ny)
    % Row and column neighbours of a grid stored column by column.
    [I, J] = ndgrid(1:nz, 1:ny);
    nbr = (abs(I(:) - I(:)') + abs(J(:) - J(:)')) == 1;
end

function nbr = sunflower_nbr(pos)
    % Golden-angle placement: through each microphone run two visible spiral
    % rows (parastichies), whose index offsets are two consecutive Fibonacci
    % numbers. For microphone m they are the pair (F_k, F_k+1) whose
    % microphones m +- F_k, m +- F_k+1 lie closest to it on average; these
    % up to four microphones are its pattern neighbours.
    N = size(pos, 1);  fib = [1 2 3 5 8 13 21 34 55];  nbr = false(N);
    for m = 1:N
        best = inf;
        for k = 1:numel(fib) - 1
            j = m + [-fib(k), fib(k), -fib(k + 1), fib(k + 1)];  j = j(j >= 1 & j <= N);
            d = mean(hypot(pos(j, 1) - pos(m, 1), pos(j, 2) - pos(m, 2)));
            if numel(j) >= 2 && d < best, best = d; jb = j; end
        end
        nbr(m, jb) = true;
    end
end
