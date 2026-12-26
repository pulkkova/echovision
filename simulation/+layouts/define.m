function F = define(name, n_int, p)
%DEFINE Parameter names and ranges of a family at integer value n_int.
%   Radii and spacings in m, angles in rad. Ranges marked log are decoded
%   on a logarithmic scale.
    mm = 1e-3;
    % Rows: name, low, high, log scale.
    in = {10*mm, 40*mm, 0};  out = {50*mm, 95*mm, 0};  g = {1, 4, 1};
    switch name
        case 'grid_sep'                                  % per axis: inner, outer position, growth
            par = [{'y_in'}, in; {'y_out'}, out; {'y_g'}, g; ...
                   {'z_in'}, in; {'z_out'}, out; {'z_g'}, g];
        case 'grid_rc'                                   % as grid_sep, changing from centre to edge row
            par = [{'y_in'}, in; {'y_out'}, out; {'y_bow', 0.8, 1.25, 1}; {'y_g_c'}, g; {'y_g_e'}, g; ...
                   {'z_in'}, in; {'z_out'}, out; {'z_bow', 0.8, 1.25, 1}; {'z_g_c'}, g; {'z_g_e'}, g];
        case 'rings'                                     % ring radii; twist in ring spacings
            par = [{'r_in'}, in; {'r_out'}, out; {'g'}, g; {'twist', 0, 0.5, 0; 'theta0', 0, 2*pi, 0}];
        case {'spiral1', 'spiralN'}                      % g: gap between turns and step along the arm
            if strcmp(name, 'spiral1'), tr = {1, 4, 1}; else, tr = {0.25, 1.5, 1}; end
            par = [{'r_in'}, in; {'r_out'}, out; {'g'}, g; {'turns'}, tr; {'theta0', 0, 2*pi, 0}];
        case 'sunflower'                                 % g: area per microphone, edge over centre
            par = [{'r_in'}, in; {'r_out'}, out; {'g'}, g; {'theta0', 0, 2*pi, 0}];
    end
    F.name = name;  F.n_int = n_int;  F.n_mics = p.req.n_mics;
    F.names = par(:, 1)';  F.lo = cell2mat(par(:, 2))';  F.hi = cell2mat(par(:, 3))';
    F.logscale = logical(cell2mat(par(:, 4)))';
end
