% +MEASURES Measures of a response or a map, the score, verification measures (plan 3D, 3E).
%
%   Every measure is defined once, on a response handle resp(s) that returns
%   power at direction cosines s (N x 2): for an ideal response the direct
%   sum of acoustics.response, for a simulated map measures.map_resp.
%   Angles in degrees.
%
%   Settings and curves
%     S = measures.settings(p)          scan grid, view samples, rays, cut settings
%     f = measures.band(f1, f2, step)   curve frequencies, both edges included
%   Measures of a map (3D)
%     m = measures.ideal(resp, s0, S)   main peak, error, main response, widths, unwanted peak
%     resp = measures.map_resp(G, S)    response handle of a map G on the scan grid
%     w = measures.cut_width(resp, a, e, dirn, P0, S)   -3 dB width of one cut
%     [wh, wv] = measures.widths(pos, f, s0, S)         widths of an ideal response
%   Fast form in k = f(u - v)/c and the score (3C, 3E)
%     rb = measures.mainlobe(pos, S)    main-response boundary in k
%     u = measures.unwanted(pos, f, s0, rb, S)          unwanted peak of one condition [dB]
%     G = measures.kgrid(p, f_top, S)   k grid and region of every required condition
%     [sc, k, rb] = measures.score(pos, G)              strongest unwanted peak over the region [dB]
%   Verification measures (Steps 5, 6)
%     measures.rel_power, noise_floor, variation, contrast, dip, width1d, peak1d, side1d
