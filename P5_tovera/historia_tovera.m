function h = historia_tovera(veh, vol, etapa, frac_Pc)
% HISTORIA_TOVERA  Funcionament de la tovera d'una etapa instant a instant al llarg del vol simulat.
%
%   Etapa 1: Pc(t) i cabal de simula_motor (via veh.E1); la tovera NO canvia Pc(t) (la gola és fixa).
%   Etapa 2: Pc i cabal constants (pressió regulada).
%   La pressió exterior surt de l'altitud h(t) del vol (vol.cami).
%
%   Sortida: t, h, pa, Pc, mdot, pe, F, F_buit, F_adapt (tovera que s'adaptés a cada instant), CF, Isp,
%   eps_adapt, m (massa del vehicle), sep, It, dv (Delta v propulsiu = integral de F/m).
if nargin < 4, frac_Pc = 0.5; end
g0 = veh.par.g0;
[tc, iu] = unique(vol.cami.t);  hc = vol.cami.h(iu);

switch etapa
    case 1
        [t, ie] = unique(veh.E1.t(:));  Pc = veh.E1.Pc(ie);  mdot = veh.E1.mdot(ie);
        Pc = Pc(:);  mdot = mdot(:);
        alt = interp1(tc, hc, t, 'linear', hc(end));
        [~, pa] = atmosfera(alt);
        g = veh.par.prop.gamma_n;  eta = veh.par.eta.CF;  At = veh.E1.At;
        pr = pr_de_eps(g, veh.E1.eps);
        T1 = struct('At', At, 'eps', veh.E1.eps, 'pre', pr, 'gn', g, 'etaCF', eta);
        F = arrayfun(@(p, q) empenyiment_vol(1, T1, p, q), Pc, pa);
        T0 = T1;  Fv = arrayfun(@(p) empenyiment_vol(1, T0, p, 0), Pc);
        pe = pr*Pc;
        sep = pe < 0.4*pa;
        m = veh.m0 - cumtrapz(t, mdot);
        util = Pc >= frac_Pc*max(Pc);
    case 2
        t = linspace(0, veh.E2.tb, 400)';
        alt = interp1(tc, hc, vol.t.ig2 + t, 'linear', hc(end));
        [~, pa] = atmosfera(alt);
        g = veh.in.gamma;  At = veh.liq.At;
        Pc = veh.in.Pc*ones(size(t));  mdot = veh.E2.mdot*ones(size(t));
        pr = pr_de_eps(g, veh.in.eps);
        E = struct('F_vac', veh.E2.F_vac, 'Ae', veh.E2.Ae);
        F = arrayfun(@(q) empenyiment_vol(2, E, [], q), pa);
        Fv = veh.E2.F_vac*ones(size(t));
        eta = veh.E2.F_vac/(CF_ideal(g, veh.in.eps, veh.in.Pc, 0)*veh.in.Pc*At);   % eta_CF equivalent
        pe = pr*Pc;
        sep = pe < 0.4*pa;
        m = veh.m_fl + veh.E2.mp + veh.E2.ms - mdot.*t;
        util = true(size(t));
end

% Empenyiment d'una tovera ideal adaptada a cada instant (pe = pa): referència, no realitzable
prc = (2/(g+1))^(g/(g-1));
Fa = zeros(size(t));  ea = nan(size(t));
for k = 1:numel(t)
    r = pa(k)/Pc(k);
    if r < prc && r > 1e-6
        ea(k) = eps_de_pr(g, r);
        Fa(k) = eta*CF_ideal_pr(g, r)*Pc(k)*At;
    elseif r <= 1e-6
        Fa(k) = NaN;                       % al buit la tovera adaptada seria infinita
    end
end

h.t = t;  h.h = alt;  h.pa = pa;  h.Pc = Pc;  h.mdot = mdot;  h.pe = pe;  h.F = F;  h.F_buit = Fv;
h.F_adapt = Fa;  h.eps_adapt = ea;  h.m = m;  h.sep = sep;  h.util = util;
h.CF = F./(Pc*At);
h.Isp = F./(max(mdot, eps)*g0);
h.It = trapz(t, F);
h.dv = trapz(t, F./m);
h.Isp_mitja = h.It/(trapz(t, mdot)*g0);
h.pe_pa_min = min(pe(util)./pa(util));
end

function CF = CF_ideal_pr(g, pr)
% CF d'una tovera adaptada (pe = pa): només el terme de quantitat de moviment
CF = sqrt(2*g^2/(g-1) * (2/(g+1))^((g+1)/(g-1)) * (1 - pr^((g-1)/g)));
end
