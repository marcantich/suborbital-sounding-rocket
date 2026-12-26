function [lat, lon] = geo_dir(p, az, s, Re)
% GEO_DIR  Punt a distància s [m] sobre el cercle màxim des de p = [lat lon] amb azimut az [graus].
% (Mateixa funció que la local d'apuntat_balistic.m.)
ds  = s/Re;
lat = asind(sind(p(1))*cos(ds) + cosd(p(1))*sin(ds).*cosd(az));
lon = p(2) + atan2d(sind(az).*sin(ds)*cosd(p(1)), cos(ds) - sind(p(1))*sind(lat));
end
