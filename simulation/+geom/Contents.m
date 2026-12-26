% +GEOM Coordinates, directions and the camera view (plan 3A, 3H).
%
%   Array centre at the origin in the Y-Z plane of the board: +X forward,
%   +Y right (seen from behind, as in the camera image), +Z up. Horizontal
%   angle a is positive toward +Y, vertical angle e toward +Z; angles in
%   degrees. Direction u = (cos e cos a, cos e sin a, sin e); its direction
%   cosines s = (u_y, u_z).
%
%   u = geom.direction(a, e)    unit vectors of angles, N x 3
%   s = geom.dircos(a, e)       direction cosines of angles, N x 2
%   [a, e] = geom.angles(s)     angles of direction cosines
%   u = geom.unit(s)            unit vectors in front of direction cosines, N x 3
%   V = geom.camera_view(p)     viewing area of the camera and the standard positions
%   [A, E] = geom.display_grid(V, p)   angle grid of every displayed map
