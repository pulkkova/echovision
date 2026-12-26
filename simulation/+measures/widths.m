function [wh, wv] = widths(pos, f, s0, S)
%WIDTHS Horizontal and vertical -3 dB widths [deg] of the ideal response at
%   frequency f for each true direction s0(n, :). The main peak of an ideal
%   response is the true direction itself (A = 1 there).
    wh = zeros(size(s0, 1), 1);  wv = wh;
    for n = 1:size(s0, 1)
        resp = @(s) acoustics.response(pos, f, s0(n, :), s, S.c);
        [a, e] = geom.angles(s0(n, :));
        wh(n) = measures.cut_width(resp, a, e, 'h', 1, S);
        wv(n) = measures.cut_width(resp, a, e, 'v', 1, S);
    end
end
