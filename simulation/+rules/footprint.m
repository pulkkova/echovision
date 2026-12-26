function c = footprint(p)
%FOOTPRINT Microphone cell parts as local rectangles [u_min u_max v_min v_max] [m]:
%   package, package with tolerance, capacitor strip beyond the VDD end, pads,
%   and the courtyard (placement margin around the whole cell) used by the rules.
    lo = -p.mic.port_end;  hi = p.mic.len - p.mic.port_end;  w = p.mic.wid / 2;
    t  = p.mic.tol;
    c.package     = [lo hi -w w];
    c.package_tol = [lo - t, hi + t, -w - t, w + t];
    u_cap         = hi + t + p.rule.cap_gap;
    c.caps        = [u_cap, u_cap + p.rule.cap_len, -w, w];
    m             = p.rule.courtyard;
    c.courtyard   = [lo - t - m, u_cap + p.rule.cap_len + m, -w - t - m, w + t + m];
    % Pads (datasheet p12): 0.75 x 0.45 mm, rows 1.48 and 2.18 mm from the port, +-0.85 mm across.
    pu = [1.48 1.48 2.18 2.18] * 1e-3;  pv = [-0.85 0.85 -0.85 0.85] * 1e-3;
    for k = 1:4
        c.(sprintf('pad%d', k)) = [pu(k) - 0.225e-3, pu(k) + 0.225e-3, pv(k) - 0.375e-3, pv(k) + 0.375e-3];
    end
end
