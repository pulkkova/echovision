function K = keepout(p)
%KEEPOUT Keep-out areas of the board [m]: lens-hole radius, edge limit of |y| and |z|,
%   screw centres and keep-out radius.
    h = p.req.board_max / 2;  s = h - p.rule.screw_c;
    K.hole_r  = p.rule.hole_d / 2 + p.rule.hole_clear;
    K.edge    = h - p.rule.edge;
    K.screw_c = [-s -s; s -s; s s; -s s];
    K.screw_r = p.rule.screw_keep;
end
