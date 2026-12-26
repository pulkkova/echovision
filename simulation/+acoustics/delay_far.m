function tau = delay_far(pos, u, c)
%DELAY_FAR Arrival delay tau(m, n) = -r_m . u_n / c of a distant source [s], relative to the origin.
    r   = [zeros(size(pos, 1), 1), pos];
    tau = -(r * u') / c;
end
