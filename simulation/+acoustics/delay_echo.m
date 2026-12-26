function tau = delay_echo(pos, t, q, c)
%DELAY_ECHO Echo time tau(m, n) of a reflector at point q(n, :) [s]: from the
%   transmitter at t to the reflector and back to microphone m, counted from
%   the chirp start. Points (x, y, z) [m]; pos (y, z) of the microphones.
    r  = [zeros(size(pos, 1), 1), pos];
    dt = vecnorm(q - t, 2, 2)';
    dr = sqrt((r(:, 1) - q(:, 1)').^2 + (r(:, 2) - q(:, 2)').^2 + (r(:, 3) - q(:, 3)').^2);
    tau = (dt + dr) / c;
end
