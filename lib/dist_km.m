function d = dist_km(lat1, lon1, lat2, lon2)
% DIST_KM  Distància sobre el cercle màxim [km] entre punts [graus] (haversine, R = 6371 km, H-04).
% Admet vectors (o un vector contra un punt).
a = sind((lat2 - lat1)/2).^2 + cosd(lat1).*cosd(lat2).*sind((lon2 - lon1)/2).^2;
d = 2*6371*asin(sqrt(a));
end
