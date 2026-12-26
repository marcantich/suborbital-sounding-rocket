%% ESTAT A L'APAGADA (font unica per a mission_requirements i apuntat_balistic)
% Ascens rectilini des de la plataforma amb elevacio alpha [graus] fins a l'altitud h_bo.
% Marc 2D centrat a la Terra: x horitzontal a la plataforma (direccio de tir), z vertical.
% v_bo s'imposa perque l'el·lipse arribi exactament a h_apog (energia + moment angular):
%   v^2*(1 - (r*cos(gam)/r_ap)^2) = 2*mu*(1/r - 1/r_ap)
% gam = angle de la velocitat respecte l'horitzontal LOCAL a l'apagada (= alpha + angle central:
% en avançar, l'horitzontal local s'inclina cap avall).
% La recta d'ascens acaba a r = Re + h_bo (esfera): x_bo i z_bo (alcada sobre el pla local del llancament,
% z_bo != h_bo) surten de geom_ascens (l(h) = sqrt(Re^2 sin^2(a) + 2 Re h + h^2) - Re sin(a)).
% h_bo o alpha poden ser vectors (fila).
function [rb, vb, v_bo, gam] = estat_burnout(h_bo, h_apog, alpha, mu, Re)
    [~, zb, x] = geom_ascens(h_bo, alpha, Re);
    z    = Re + zb;
    r    = hypot(x, z);
    gam  = alpha + atan2d(x, z);
    r_ap = Re + h_apog;
    v_bo = sqrt(2*mu*(1./r - 1/r_ap)./(1 - (r.*cosd(gam)/r_ap).^2));
    rb   = [x; z + 0*x];
    vb   = v_bo.*[cosd(alpha); sind(alpha)];
end
