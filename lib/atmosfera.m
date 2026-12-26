function [rho, p, T, a] = atmosfera(h)
% ATMOSFERA  Densitat, pressió, temperatura i velocitat del so a l'altitud geomètrica h [m].
% Mateix model que P1-P2 (rho_atm.m: ISA fins a 80 km + US76 fins a 100 km; pressio_ISA.m), tabulat
% una sola vegada cada 25 m i interpolat (el simulador la crida milers de vegades). Per sobre de
% 100 km la densitat s'extrapola exponencialment i a partir de 150 km es pren nul·la.
persistent GR GP GT Hmax
if isempty(GR)
    H  = (0:25:150e3)';
    r  = rho_atm(H);  pp = pressio_ISA(H);
    i100 = H > 100e3;                                  % extrapolació exponencial (escala dels últims 5 km)
    k = find(H <= 100e3, 1, 'last');  j = find(H <= 95e3, 1, 'last');
    Hs = (H(k) - H(j))/log(r(j)/r(k));
    r(i100)  = r(k)*exp(-(H(i100) - H(k))/Hs);
    pp(i100) = pp(k)*exp(-(H(i100) - H(k))/Hs);
    GR = griddedInterpolant(H, log(r), 'linear', 'nearest');
    GP = griddedInterpolant(H, log(pp), 'linear', 'nearest');
    GT = griddedInterpolant(H, pp./(r*287.05287), 'linear', 'nearest');
    Hmax = H(end);
end
hc  = min(max(h, 0), Hmax);
rho = exp(GR(hc));  p = exp(GP(hc));  T = GT(hc);
a   = sqrt(1.4*287.05287*T);
rho(h > Hmax) = 0;  p(h > Hmax) = 0;
end
