function p4 = iteracio_P4(par, Isp1, eps1)
% ITERACIO_P4  Repartiment de masses de la fase P4 (mateixes equacions que p4_iter1.py).
% Dimensiona de dalt a baix: primer l'etapa 2 (massa útil = càpsula) i després l'etapa 1.
%   Isp1 [s] : Isp lliurada del motor sòlid (la que surt de la simulació)
%   eps1 [-] : índex estructural de l'etapa 1
if nargin < 2 || isempty(Isp1), Isp1 = par.req.Isp1; end
if nargin < 3 || isempty(eps1), eps1 = par.p4.eps1;  end
q   = par.p4;
dv1 = q.dv_ideal - q.dv2;

[mp2, ms2] = etapa(q.dv2, q.Isp2, q.eps2, q.m_fl, par.g0);
mu1        = q.m_fl + mp2 + ms2;
[mp1, ms1, R1] = etapa(dv1, Isp1, eps1, mu1, par.g0);

p4.Isp1 = Isp1;  p4.eps1 = eps1;
p4.mp1  = mp1;   p4.ms1  = ms1;   p4.mu1 = mu1;   p4.R1 = R1;
p4.m0   = mu1 + ms1 + mp1;        % massa a l'enlairament
p4.mf1  = mu1 + ms1;              % massa a l'apagada de l'etapa 1
p4.mp2  = mp2;   p4.ms2  = ms2;
end

function [mp, ms, R] = etapa(dv, Isp, eps, mu, g0)
R   = exp(dv/(Isp*g0));
lam = (1 - R*eps)/(R - 1);
if lam <= 0
    error('iteracio_P4: R*eps >= 1, l''etapa no pot donar el Delta v demanat (Isp = %.1f s, eps = %.2f).', Isp, eps);
end
mtot = mu/lam;
mp   = (1 - eps)*mtot;
ms   = eps*mtot;
end
