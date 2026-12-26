function C = catalog()
%CATALOG The six layout families, their integer parameter and the rotations.
%   C.names      family names
%   C.labels     the same in words
%   C.int_name   name of the integer parameter ('' where none)
%   C.int_all    its allowed values
%   C.rots       microphone rotations: 'equal' (every long end toward +Z),
%                'radial' (away from the centre), 'along' (along the family's
%                curve: rows for grids, tangential for rings and the sunflower)
    C.names    = {'grid_sep', 'grid_rc', 'rings', 'spiral1', 'spiralN', 'sunflower'};
    C.labels   = {'Grid, separable', 'Grid, row-and-column', 'Concentric rings', ...
                  'Single-arm spiral', 'Multi-arm spiral', 'Sunflower'};
    C.int_name = {'columns', 'columns', 'rings', '', 'arms', ''};
    C.int_all  = {[4 8 16], [4 8 16], 2:6, 1, [2 4 8], 1};
    C.rots     = {'equal', 'radial', 'along'};
end
