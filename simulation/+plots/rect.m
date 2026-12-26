function rect(r, col, style, rot_deg, ctr)
%RECT Rectangle r = [x1 x2 y1 y2] [m], rotated by rot_deg about the origin and
%   shifted by ctr [m] (both optional), drawn in mm.
    if nargin < 4, rot_deg = 0; end
    if nargin < 5, ctr = [0 0]; end
    x = r([1 2 2 1 1]);  y = r([3 3 4 4 3]);
    R = [cosd(rot_deg) -sind(rot_deg); sind(rot_deg) cosd(rot_deg)];
    xy = R * [x; y];
    plot(1e3 * (xy(1, :) + ctr(1)), 1e3 * (xy(2, :) + ctr(2)), style, 'Color', col, 'LineWidth', 1.2);
end
