function D = evaluate(L, E, A)
%EVALUATE Rules of layout L; when they pass, its performance A (computed here
%   unless given: it does not depend on the rotation) and the objective D.obj.
    D.rules = rules.check(L, E.p, E.p.req.pattern_min);
    D.perf = [];  D.feasible = false;
    if D.rules.violation > 0
        D.obj = 100 + D.rules.violation;  return;
    end
    if nargin < 3 || isempty(A), A = search.performance(L.pos, E); end
    D.perf = A;  D.feasible = A.violation == 0;
    if D.feasible, D.obj = A.score; else, D.obj = 100 + A.violation; end
end
