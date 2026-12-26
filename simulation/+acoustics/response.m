function A = response(pos, f, s0, s, c)
%RESPONSE Ideal response A(v) for the true direction s0 and the scanned
%   directions s (N x 2): B(k) at k = f(s0 - s)/c.
    A = acoustics.response_k(pos, (f / c) * (s0(:)' - s));
end
