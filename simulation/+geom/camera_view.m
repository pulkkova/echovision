function V = camera_view(p)
%CAMERA_VIEW Viewing area of the camera (Step 1 V1, from the Step 2 lens data).
%   V.edge_s, edge_a, edge_e   outline of the 720p image, counter-clockwise
%   V.pos_name, pos_s, pos_a, pos_e   standard positions: centre, edge midpoints, corners
%   V.a_max, e_max             smallest angle rectangle holding the image (map axes)
%   V.inside(s)                true for direction cosines inside the view
%   V.k, f_paraxial            lens fit and the focal length it implies

    % The lens maps image radius rho to angle theta. An odd polynomial
    % theta = k1 rho + k3 rho^3 + k5 rho^5 passes exactly through the three
    % half-angles of the full sensor (vertical, horizontal, diagonal).
    w   = p.cam.sensor_full / 2;                       % full-sensor half size [m]
    rho = [w(2); w(1); hypot(w(1), w(2))];             % V, H, D image radius
    th  = deg2rad(p.cam.fov_full([3 2 1]) / 2);        % V, H, D half-angle
    k   = [rho, rho.^3, rho.^5] \ th(:);
    V.k = k;                                           % [rad/m, rad/m^3, rad/m^5]
    V.f_paraxial = 1 / k(1);

    % Outline of the 720p image area, counter-clockwise, as image points [m].
    h  = p.cam.sensor_720p / 2;  n = p.method.view_edge_pts;
    t  = linspace(-1, 1, n)';  t = t(1:end-1);
    xy = [h(1) * [ones(size(t)); -t; -ones(size(t)); t], ...
          h(2) * [t; ones(size(t)); -t; -ones(size(t))]];
    V.edge_s = image_to_dircos(xy, k);
    [V.edge_a, V.edge_e] = geom.angles(V.edge_s);

    % Standard positions: centre, edge midpoints, corners.
    V.pos_name = {'centre'; 'right'; 'top'; 'left'; 'bottom'; ...
                  'top right'; 'top left'; 'bottom left'; 'bottom right'};
    pxy = [0 0; h(1) 0; 0 h(2); -h(1) 0; 0 -h(2); ...
           h(1) h(2); -h(1) h(2); -h(1) -h(2); h(1) -h(2)];
    V.pos_s = image_to_dircos(pxy, k);
    [V.pos_a, V.pos_e] = geom.angles(V.pos_s);

    V.a_max = max(abs(V.edge_a));
    V.e_max = max(abs(V.edge_e));
    V.inside = @(s) inpolygon(s(:, 1), s(:, 2), V.edge_s(:, 1), V.edge_s(:, 2));
end

function s = image_to_dircos(xy, k)
    % Image point (right, up) [m] to direction cosines: image right = +Y, up = +Z.
    rho = hypot(xy(:, 1), xy(:, 2));
    th  = k(1) * rho + k(2) * rho.^3 + k(3) * rho.^5;
    psi = atan2(xy(:, 2), xy(:, 1));
    s   = [sin(th) .* cos(psi), sin(th) .* sin(psi)];
end
