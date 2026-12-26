function Z = halton(N, n)
%HALTON First N points of the n-dimensional Halton sequence (index 1 to N),
%   evenly spread over [0, 1)^n: coordinate k is the radical inverse of the
%   index in the k-th prime.
    b = primes(1000);  Z = zeros(N, n);
    for k = 1:n
        i = (1:N)';  f = 1;
        while any(i > 0)
            f = f / b(k);  Z(:, k) = Z(:, k) + f * mod(i, b(k));  i = floor(i / b(k));
        end
    end
end
