function out = outside(d, rb)
%OUTSIDE True where offset d (N x 2) from the peak lies beyond the main-response boundary rb.
    [rad, x] = polar_index(d, numel(rb));
    out = beyond(rad, x, rb);
end
