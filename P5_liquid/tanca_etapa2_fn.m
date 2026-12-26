function [liq, in, eps2, hist] = tanca_etapa2_fn(dv2, par, in, mostra)
% TANCA_ETAPA2_FN  Bucle de l'etapa 2 per a un Delta v2 donat (vegeu l'explicació a tanca_etapa2.m).
%   1. Amb eps_s2, Tsiolkovsky dona el propergol de l'etapa 2 (eq. 7.16-7.17, com iteracio_P4.m).
%   2. Amb aquest propergol, F = m_p2*Isp*g0/tb i dimensiona_liq dona la massa inert real.
%   3. eps_s2 nou = m_s2/(m_s2 + m_p2). Es repeteix fins que no canvia (< 1e-4).
% [HIPÒTESI] tb de l'etapa 2 fix (el de P4): si creix el propergol, creix l'empenyiment.
if nargin < 4, mostra = false; end
g0 = par.g0;  m_fl = par.p4.m_fl;  Isp2 = in.Isp;  tb2 = in.tb;
in.mostra = false;
eps2 = par.p4.eps2;  hist = zeros(0, 5);
for k = 1:50
    R2  = exp(dv2/(Isp2*g0));
    lam = (1 - R2*eps2)/(R2 - 1);
    if lam <= 0
        error('R2*eps2 >= 1: l''etapa 2 no pot donar %.0f m/s amb eps_s2 = %.3f.', dv2, eps2);
    end
    mE2 = m_fl/lam;
    mp2 = (1 - eps2)*mE2;
    in.F = mp2*Isp2*g0/tb2;
    liq  = dimensiona_liq(in);
    hist(end+1, :) = [k, eps2, mp2, liq.ms2, liq.eps_s2]; %#ok<AGROW>
    if abs(liq.eps_s2 - eps2) < 1e-4, eps2 = liq.eps_s2; break, end
    eps2 = liq.eps_s2;
end
if k == 50, warning('tanca_etapa2_fn: no ha convergit (dv2 = %.0f m/s).', dv2); end
if mostra
    fprintf(' pas   eps_s2   m_p2[kg]  m_s2[kg]  eps_s2 nou\n');
    fprintf(' %3d   %6.4f   %7.2f   %7.2f   %6.4f\n', hist');
end
end