function resp = map_resp(G, S)
%MAP_RESP Response handle of a map G on the scan grid (rows e, columns a), read
%   between its points by cubic splines in a and e; NaN outside the unit disk.
    F = griddedInterpolant({S.e, S.a}, G, 'spline');
    resp = @(s) read_map(F, s);
end

function y = read_map(F, s)
    in = sum(s.^2, 2) <= 1;  y = NaN(size(s, 1), 1);
    [a, e] = geom.angles(s(in, :));  y(in) = F(e(:), a(:));
end
