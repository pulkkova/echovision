function tau = delay_near(pos, q, c)
%DELAY_NEAR Arrival delay tau(m, n) of a source at point q(n, :) [s]: travel time
%   to microphone m minus the travel time to the origin.
    r   = [zeros(size(pos, 1), 1), pos];
    tau = zeros(size(pos, 1), size(q, 1));
    for n = 1:size(q, 1)
        tau(:, n) = (vecnorm(r - q(n, :), 2, 2) - norm(q(n, :))) / c;
    end
end
