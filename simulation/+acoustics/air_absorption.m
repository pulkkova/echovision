function a = air_absorption(f, temp, rh)
%AIR_ABSORPTION Air absorption [dB/m] (ISO 9613-1) at sea-level pressure, at
%   frequencies f [Hz] (column) for every combination of temperature temp [C]
%   and relative humidity rh [%] on a grid: one column per combination.
    [Tc, H] = meshgrid(linspace(temp(1), temp(2), 4), linspace(rh(1), rh(2), 7));
    a = zeros(numel(f), numel(Tc));
    for k = 1:numel(Tc)
        T = Tc(k) + 273.15;  T0 = 293.15;
        h = 100 * water_fraction(Tc(k), H(k));            % molar water vapour [%]
        fo = 24 + 4.04e4 * h * (0.02 + h) / (0.391 + h);
        fn = (T / T0)^(-1/2) * (9 + 280 * h * exp(-4.170 * ((T / T0)^(-1/3) - 1)));
        a(:, k) = 8.686 * f.^2 .* (1.84e-11 * (T / T0)^(1/2) + (T / T0)^(-5/2) * ...
            (0.01275 * exp(-2239.1 / T) ./ (fo + f.^2 / fo) + 0.1068 * exp(-3352 / T) ./ (fn + f.^2 / fn)));
    end
end
