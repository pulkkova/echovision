function B = response_kgrid(pos, ky, kz)
%RESPONSE_KGRID B(k) on a grid of k = f(u - v)/c: B(i, j) at (ky(j), kz(i)).
%   exp(j 2 pi (ky y + kz z)) separates, so the sum is one matrix product.
    Ey = exp(1j * 2 * pi * pos(:, 1) * ky(:)');        % N x numel(ky)
    Ez = exp(1j * 2 * pi * kz(:) * pos(:, 2)');        % numel(kz) x N
    B  = abs(Ez * Ey / size(pos, 1)).^2;
end
