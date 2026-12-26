function R = check(L, p, Q_min)
%CHECK Every rule of layout L (+rules/Contents.m).
%   R.overlap, hole, edge, screw   depths [m]; R.pattern = Q_min - Q
%   R.pass_*, R.pass               pass flags (depth <= 0)
%   R.violation                    total violation for the search: depths in mm
%                                  plus the pattern shortfall
    [ctr, hu, hv, eu, ev] = boxes(L, p);  K = rules.keepout(p);  N = size(ctr, 1);

    % Overlap of every pair (separating axes): the depth of a pair is the
    % smallest overlap over the four rectangle axes; > 0 means they overlap.
    [i, j] = find(triu(true(N), 1));
    d  = ctr(j, :) - ctr(i, :);
    near = hypot(d(:, 1), d(:, 2)) < 2 * hypot(hu, hv);
    i = i(near);  j = j(near);  d = d(near, :);
    depth = inf(numel(i), 1);
    for ax = {eu(i, :), ev(i, :), eu(j, :), ev(j, :)}
        n  = ax{1};
        ra = hu * abs(sum(eu(i, :) .* n, 2)) + hv * abs(sum(ev(i, :) .* n, 2));
        rb = hu * abs(sum(eu(j, :) .* n, 2)) + hv * abs(sum(ev(j, :) .* n, 2));
        depth = min(depth, ra + rb - abs(sum(d .* n, 2)));
    end
    R.overlap = max([depth; -inf]);
    R.overlap_pairs = [i(depth > 0), j(depth > 0)];

    % Keep-out circles: depth = radius - signed distance from the centre to the cell.
    R.hole  = max(K.hole_r - box_dist([0 0], ctr, hu, hv, eu, ev));
    R.screw = -inf;
    for k = 1:size(K.screw_c, 1)
        R.screw = max(R.screw, max(K.screw_r - box_dist(K.screw_c(k, :), ctr, hu, hv, eu, ev)));
    end

    % Board edge margin: the farthest cell corner beyond the usable square.
    C = rules.corners(L, p);
    R.edge = max(max(abs(C), [], [2 3])) - K.edge;

    % Pattern measure.
    R.Q = rules.pattern(L);
    R.pattern = Q_min - R.Q;

    R.pass_overlap = R.overlap <= 0;  R.pass_hole = R.hole <= 0;
    R.pass_edge = R.edge <= 0;        R.pass_screw = R.screw <= 0;
    R.pass_pattern = R.pattern <= 0;
    R.pass = R.pass_overlap && R.pass_hole && R.pass_edge && R.pass_screw && R.pass_pattern;
    R.violation = 1e3 * (max(R.overlap, 0) + max(R.hole, 0) + max(R.edge, 0) + max(R.screw, 0)) ...
                + max(R.pattern, 0);
end

function sd = box_dist(q, ctr, hu, hv, eu, ev)
    % Signed distance from point q to each rectangle (negative inside).
    w  = q - ctr;
    pu = abs(sum(w .* eu, 2)) - hu;  pv = abs(sum(w .* ev, 2)) - hv;
    sd = hypot(max(pu, 0), max(pv, 0)) + min(max(pu, pv), 0);
end
