function rb = rays(resp, s0, th, tmax, step, P0, rise)
%RAYS Main-response boundary: along each ray from s0 at angle th, the first
%   local minimum from which the response rises again by more than rise * P0
%   (so ripples shallower than that do not count). inf where the ray ends
%   (at tmax) first.
    nr = numel(th);  n = [cos(th(:)), sin(th(:))];
    rb = inf(nr, 1);  chunk = 32;  d = rise * P0;
    act = (1:nr)';  ymin = repmat(P0, nr, 1);  tmin = zeros(nr, 1);  t0 = 0;
    while ~isempty(act)
        t = t0 + step * (1:chunk);                           % 1 x chunk
        P = s0 + kron(t', ones(numel(act), 1)) .* repmat(n(act, :), chunk, 1);
        Y = reshape(resp(P), numel(act), chunk);
        Y(t > tmax(act)) = NaN;
        done = false(numel(act), 1);
        for j = 1:chunk                                      % along the ray
            y = Y(:, j);  live = ~done;
            lower = live & y < ymin(act);
            ymin(act(lower)) = y(lower);  tmin(act(lower)) = t(j);
            hit = live & y > ymin(act) + d;
            rb(act(hit)) = tmin(act(hit));
            done = done | hit | isnan(y);
        end
        act = act(~done);  t0 = t(end);
    end
end
