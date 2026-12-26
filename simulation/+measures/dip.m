function d = dip(x, y_db, x1, x2)
%DIP Two-source or echo-pair dip [dB]: depth of the minimum between the two
%   peaks nearest x1 and x2, relative to the weaker peak. NaN (not separated)
%   when both are one peak.
    [~, p1, i1] = measures.peak1d(x, y_db, x1);  [~, p2, i2] = measures.peak1d(x, y_db, x2);
    if i1 == i2, d = NaN; return; end
    seg = y_db(min(i1, i2):max(i1, i2));
    d = min(p1, p2) - min(seg);
end
