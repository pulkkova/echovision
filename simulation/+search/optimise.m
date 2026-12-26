function R = optimise(F, E, opt, fix)
%OPTIMISE Best design of family F for every rotation.
%   1. Sample: the first opt.n_sample points of the Halton sequence, evenly
%      spread over the parameter ranges. Each set's performance is computed
%      once and shared by the rotations.
%   2. Refine: for each rotation, the opt.n_refine best sets by compass search.
%   fix (optional): z values to hold, NaN where the search is free.
%   R.Z, R.obj    every sampled set and its objective per rotation
%   R.width, R.peak   its worst width and strongest unwanted peak per mode; both
%                 NaN where the rules fail at every rotation, the peak also
%                 where a width fails
%   R.rot(r)      starts, refinement ends and their objectives, and the best:
%                 z, obj, x, layout L and its full evaluation D
    t = tic;  rots = layouts.catalog().rots;  nr = numel(rots);
    if nargin < 4, fix = NaN(1, numel(F.lo)); end
    free = isnan(fix);  n = sum(free);
    full = @(z) put(fix, free, z);
    make = @(z, rot) layouts.make(F, layouts.decode(F, full(z)), rot);
    Z = search.halton(opt.n_sample, n);  obj = zeros(opt.n_sample, nr);
    W = NaN(opt.n_sample, numel(E.mode));  P = W;
    for i = 1:opt.n_sample
        L = make(Z(i, :), rots{1});  A = [];
        for r = 1:nr
            D = search.evaluate(layouts.rotate(L, rots{r}), E, A);
            if ~isempty(D.perf), A = D.perf; end
            obj(i, r) = D.obj;
        end
        if ~isempty(A), W(i, :) = A.width';  P(i, :) = A.peak'; end
    end
    R.Z = Z;  R.obj = obj;  R.width = W;  R.peak = P;  R.n_eval = opt.n_sample;  R.fix = fix;
    fprintf('  %s: %d sets sampled (%.1f min)\n', F.name, opt.n_sample, toc(t) / 60);
    for r = 1:nr
        g = @(z) search.evaluate(make(z, rots{r}), E).obj;
        [~, o] = sort(obj(:, r));  k = o(1:opt.n_refine);
        ends = zeros(numel(k), n);  fe = zeros(numel(k), 1);
        for j = 1:numel(k)
            [ends(j, :), fe(j), ne] = refine(g, Z(k(j), :), obj(k(j), r), opt);
            R.n_eval = R.n_eval + ne;
        end
        [fb, b] = min(fe);
        R.rot(r).name = rots{r};  R.rot(r).starts = k;  R.rot(r).ends = ends;  R.rot(r).ends_obj = fe;
        R.rot(r).z = ends(b, :);  R.rot(r).obj = fb;
        R.rot(r).x = layouts.decode(F, full(ends(b, :)));
        R.rot(r).L = make(ends(b, :), rots{r});  R.rot(r).D = search.evaluate(R.rot(r).L, E);
        fprintf('  %s, %s: %d refined, best %.2f dB (%.1f min)\n', F.name, rots{r}, numel(k), fb, toc(t) / 60);
    end
end

function z = put(fix, free, zf)
    z = fix;  z(free) = zf;
end

function [z, f, ne] = refine(g, z, f, opt)
    % Compass search: try z +- h along each parameter in turn, move on the
    % first gain of more than opt.min_gain, halve h when none gains, stop
    % below opt.step_min. The least gain makes the number of moves finite.
    h = opt.step0;  ne = 0;  n = numel(z);  I = eye(n);
    while h >= opt.step_min
        moved = false;
        for i = 1:n
            for s = [1 -1]
                zt = min(max(z + s * h * I(i, :), 0), 1);
                if isequal(zt, z), continue; end
                ft = g(zt);  ne = ne + 1;
                if ft < f - opt.min_gain, z = zt; f = ft; moved = true; break; end
            end
            if moved, break; end
        end
        if ~moved, h = h / 2; end
    end
end
