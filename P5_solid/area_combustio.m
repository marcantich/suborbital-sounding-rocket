function [Ab, Vp] = area_combustio(geo, L, cfg, y)
% AREA_COMBUSTIO  Àrea de combustió Ab(y) i volum de propergol Vp(y) del gra complet.
%   cfg.extrems_inhibits = true : només crema el canal (com a FINAL.m): Ab = P(y) L
%   cfg.extrems_inhibits = false: gra en N segments (tipus BATES) que també cremen per les cares
if nargin < 4, y = geo.y; end
P = interp1(geo.y, geo.P, y, 'linear', 0);
A = interp1(geo.y, geo.A, y, 'linear', 0);
if cfg.extrems_inhibits
    Ab = P*L;
    Vp = A*L;
else
    Ns = cfg.N_segments;
    Ls = max(L/Ns - 2*y, 0);
    Ab = Ns*(P.*Ls + 2*A.*(Ls > 0));
    Vp = Ns*A.*Ls;
end
end
