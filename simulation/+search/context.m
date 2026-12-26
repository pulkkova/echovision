function E = context(p, S, o)
%CONTEXT Evaluation context for upper-frequency option o (1: 20 kHz, 2: 15 kHz):
%   for each mode the top frequency of its unwanted-peak region, the limit,
%   and the width limit with its frequency; one k grid per distinct top frequency.
    f_up = p.req.f_upper(o);  act = p.req.active_band(o, :);
    E.p = p;  E.S = S;  E.o = o;
    E.mode = {'passive', 'active'};
    E.f_top = [f_up, act(2)];
    E.limit = [p.req.peak_limit, p.req.peak_limit];
    E.width_f = [p.req.width_p_f, act(1)];
    E.width_max = [p.req.width_p, p.req.width_a];
    E.width_s = S.width_s;
    [ft, ~, j] = unique(E.f_top);
    G = arrayfun(@(f) measures.kgrid(p, f, S), ft);
    E.G = G(j);
end
