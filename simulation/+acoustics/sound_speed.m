function c = sound_speed(temp, rh)
%SOUND_SPEED Speed of sound [m/s] in humid air at temperature temp [C] and
%   relative humidity rh [%], elementwise. Dry air (two-atom gas) and water
%   vapour as ideal gases; leaving out the 0.93 % argon of dry air reads about
%   0.13 m/s below Cramer (1993).
    R = 8.314462;                                       % gas constant [J/(mol K)]
    T = temp + 273.15;
    h = water_fraction(temp, rh);                       % molar fraction of water vapour
    M = (28.966 * (1 - h) + 18.016 * h) * 1e-3;         % molar mass [kg/mol]
    cv = (1 - h) * 2.5 * R + h * 3 * R;                 % heat capacity at constant volume [J/(mol K)]
    c = sqrt((1 + R ./ cv) .* R .* T ./ M);
end
