function err = symmetry(L)
%SYMMETRY Largest error of the declared symmetry of a layout [m]: grids mirrored
%   left-right and top-bottom, multi-arm spirals turned by one arm, every ring
%   evenly spaced.
    P = L.pos;  near = @(Q) max(min(hypot(Q(:, 1) - P(:, 1)', Q(:, 2) - P(:, 2)'), [], 2));
    switch L.sym
        case 'mirror'
            err = max(near(P .* [-1 1]), near(P .* [1 -1]));
        case 'rotation'
            b = 2 * pi / L.n_int;
            err = near(P * [cos(b) -sin(b); sin(b) cos(b)]');
        case 'rings'
            r = hypot(P(:, 1), P(:, 2));  err = 0;
            [~, ~, g] = uniquetol(r, 1e-9);
            for k = 1:max(g)
                th = sort(mod(atan2(P(g == k, 2), P(g == k, 1)), 2 * pi));
                dth = diff([th; th(1) + 2 * pi]);
                err = max(err, r(find(g == k, 1)) * (max(dth) - min(dth)));
            end
        otherwise
            err = 0;
    end
end
