function [ctr, hu, hv, eu, ev] = boxes(L, p)
%BOXES Centre, half sizes and axes of the courtyard rectangle of every cell.
    r  = rules.footprint(p);  r = r.courtyard;
    hu = (r(2) - r(1)) / 2;  hv = (r(4) - r(3)) / 2;  uc = (r(1) + r(2)) / 2;
    eu = [cos(L.rot), sin(L.rot)];  ev = [-eu(:, 2), eu(:, 1)];
    ctr = L.pos + uc * eu;
end
