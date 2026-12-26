function [A, E] = display_grid(V, p)
%DISPLAY_GRID Angle grid of every displayed map [deg]: over the map axes of
%   the view V, through 0 deg in a and e, at p.conv.display_step.
    st = p.conv.display_step;
    [A, E] = meshgrid(st * (-ceil(V.a_max / st):ceil(V.a_max / st)), st * (-ceil(V.e_max / st):ceil(V.e_max / st)));
end
