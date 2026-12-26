%% GEOMETRIA DE L'ASCENS RECTILINI SOBRE TERRA ESFERICA
% Recta d'elevacio alpha [graus] des del punt de llancament. Marc 2D: x horitzontal al llancament, z vertical
% (sobre el pla local del llancament). L'altitud sobre l'esfera es h = r - Re, amb r^2 = x^2 + (Re+z)^2.
% Imposant r = Re + h amb x = l*cos(alpha), z = l*sin(alpha):
%   l^2 + 2*Re*sin(alpha)*l - (2*Re*h + h^2) = 0  ->  l(h) = sqrt(Re^2 sin^2(alpha) + 2 Re h + h^2) - Re sin(alpha)
% Retorna: l (distancia recorreguda), z (= z_bo), x (= x_bo) i dl = dl/dh. h i alpha poden ser vectors.
function [l, z, x, dl] = geom_ascens(h, alpha, Re)
    s  = sind(alpha);
    q  = sqrt(Re^2*s.^2 + 2*Re*h + h.^2);
    l  = q - Re*s;
    z  = l.*s;
    x  = l.*cosd(alpha);
    dl = (Re + h)./q;
end
