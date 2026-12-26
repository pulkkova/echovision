function h = water_fraction(temp, rh)
%WATER_FRACTION Molar fraction of water vapour in air (0 to 1) at temperature
%   temp [C] and relative humidity rh [%], at sea-level pressure (ISO 9613-1
%   saturation formula). Elementwise.
    T = temp + 273.15;
    h = rh / 100 .* 10 .^ (-6.8346 * (273.16 ./ T) .^ 1.261 + 4.6151);
end
