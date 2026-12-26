function C = corners(L, p)
%CORNERS Courtyard corners of every cell of layout L, 64 x 4 x 2 [m].
    [ctr, hu, hv, eu, ev] = boxes(L, p);
    s = [-1 -1; 1 -1; 1 1; -1 1];
    C = zeros(size(ctr, 1), 4, 2);
    for k = 1:4
        C(:, k, :) = reshape(ctr + s(k, 1) * hu * eu + s(k, 2) * hv * ev, [], 1, 2);
    end
end
