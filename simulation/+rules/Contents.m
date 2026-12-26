% +RULES Step 1 physical limits and Step 2 layout rules (plan 3B, 3E).
%
%   A cell rectangle is [u_min u_max v_min v_max] in local coordinates with
%   the sound port at the origin: u along the package toward the VDD end, v
%   across it. A microphone with rotation phi has its u axis at angle phi
%   from +Y toward +Z.
%
%   Rules and sources (each gives a depth; it passes at depth <= 0):
%     overlap  cells do not overlap                        S2 2C microphone cell
%     hole     no cell within the lens-hole clearance      S1 F3, S2 2C camera
%     edge     every cell inside the board edge margin     S1 F2, S2 2C board
%     screw    no cell inside a screw keep-out             S1 F4, S2 2C board
%     pattern  pattern measure Q >= Q_min                  S1 F5
%
%   c = rules.footprint(p)        microphone cell parts, local rectangles [m]
%   K = rules.keepout(p)          keep-out areas of the board [m]
%   C = rules.corners(L, p)       cell corners of a layout, 64 x 4 x 2 [m]
%   [Q, q] = rules.pattern(L)     pattern measure Q in [0, 1], ratio q per microphone
%   R = rules.check(L, p, Q_min)  every rule: depths, pattern, pass flags, violation
