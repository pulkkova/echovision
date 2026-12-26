function z = band_noise(n, fs, band)
%BAND_NOISE Noise of n samples flat over the band [Hz], independent between the
%   64 microphones, mean square 1 at each.
    Z = fft(randn(64, n), [], 2);  f = abs(((0:n - 1) - n * ((0:n - 1) > n / 2)) * fs / n);
    Z(:, f < band(1) | f > band(2)) = 0;
    z = real(ifft(Z, [], 2));  z = z ./ sqrt(mean(z.^2, 2));
end
