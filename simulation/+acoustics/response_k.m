function B = response_k(pos, k)
%RESPONSE_K Ideal response B(k) = |(1/N) sum_m exp(j 2 pi r_m . k)|^2 at points k
%   (N x 2, cycles/m), k = f(u - v)/c.
    B = abs(mean(exp(1j * 2 * pi * (k * pos')), 2)).^2;
end
