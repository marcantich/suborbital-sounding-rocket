function sim = simula_motor(par, cfg, mot, geo, pa_fun)
% SIMULA_MOTOR  Balística interna del motor sòlid: Pc(t), F(t), m(t) i a(t).
%
% Mateix model que el solver de FINAL.m (balanç de massa a la cambra, gas ideal, llei de Vieille),
% però amb la geometria precalculada (retroces_gra.m) i integrat amb ode15s:
%   dy/dt  = r(Pc) = a (Pc/p0)^n
%   dPc/dt = (R T / Vc) [ (rho - rho_g) Ab(y) r - Pc At / c* ]
% on Vc és el volum lliure de la cambra. Quan s'acaba el propergol, la cambra es buida (tail-off).
%
%   pa_fun : @(t) pressió ambient [Pa]; per defecte, nivell del mar (cas conservador)

if nargin < 5 || isempty(pa_fun), pa_fun = @(t) par.pa_SL*ones(size(t)); end
p   = par.prop;
rho = mot.rho;  RT = p.R*p.T_ef;  cs = p.cstar;  At = mot.At;
a = p.a;  n = p.n;  p0 = p.p0;

[Ab_tab, Vp_tab] = area_combustio(geo, mot.L, cfg);
y_tab = geo.y;
i_end = find(Ab_tab > 0, 1, 'last');
y_end = y_tab(min(i_end+1, numel(y_tab)));
Vcase = pi*mot.D_int^2/4*mot.L + cfg.V_extra;

Abf = @(y) interp1(y_tab, Ab_tab, min(y, y_tab(end)), 'linear', 0);
Vpf = @(y) interp1(y_tab, Vp_tab, min(y, y_tab(end)), 'linear', 0);

rhs = @(t, s) [ a*(max(s(2),0)/p0)^n ;
                RT/(Vcase - Vpf(s(1))) * ((rho - s(2)/RT)*Abf(s(1))*a*(max(s(2),0)/p0)^n - s(2)*At/cs) ];
Pc_fi = 0.05*cfg.Pc_max;
ev  = @(t, s) esdeveniments(t, s, y_end, Pc_fi);
opt = odeset('Events', ev,'MaxStep', 0.05, 'RelTol', 1e-6, 'AbsTol', [1e-8; 1]);
[t, S] = ode15s(rhs, 0:cfg.dt:600, [0; pa_fun(0)], opt);

% Buidatge de la cambra després de l'esgotament (Ab = 0)
Pc = S(:,2);  y = S(:,1);
if Pc(end) > Pc_fi
    Vc  = Vcase - Vpf(y(end));
    tau = Vc*cs/(RT*At);
    tt  = (cfg.dt:cfg.dt:10*tau)';
    Pt  = Pc(end)*exp(-tt/tau);
    keep = Pt > 0.02*cfg.Pc_max;
    t  = [t; t(end) + tt(keep)];
    Pc = [Pc; Pt(keep)];
    y  = [y; y(end)*ones(nnz(keep),1)];
end

pa   = pa_fun(t);
mdot = Pc*At/cs;
[F, CF, sep] = tovera_empenyiment(par, mot, Pc, pa);

m_exp = cumtrapz(t, mdot);
It    = trapz(t, F);
m0    = cfg.m0_vehicle;
m     = m0 - m_exp;

[Pmax, iP] = max(Pc);
i1 = find(Pc > 0.1*Pmax, 1);  i2 = find(Pc > 0.1*Pmax, 1, 'last');
t_accio = t(i2) - t(i1);

sim.t = t;  sim.Pc = Pc;  sim.y = y;  sim.F = F;  sim.CF = CF;  sim.mdot = mdot;  sim.pa = pa;
sim.sep  = sep;
sim.m    = m;
sim.a    = F./(m*par.g0);                % acceleració que nota l'experiment (sense arrossegament)
sim.Ab   = Abf(y);
sim.It   = It;
sim.m_exp = m_exp(end);
sim.Isp  = It/(m_exp(end)*par.g0);
sim.Pc_max = Pmax;  sim.t_Pc_max = t(iP);
sim.Pc_mitja = trapz(t(i1:i2), Pc(i1:i2))/t_accio;
sim.F_max  = max(F);  sim.F_mitja = It/t_accio;
sim.a_max  = max(sim.a);
sim.t_accio = t_accio;
sim.t_b    = t(find(y >= y_end*0.999, 1));
if isempty(sim.t_b), sim.t_b = t(end); end
sim.m_residual = rho*Vpf(y(end));       % propergol que queda sense cremar
sim.f_residual = sim.m_residual/mot.mp;
sim.Pc_web = Pc(find(sim.Ab > 0, 1, 'last'));   % pressió a l'últim instant amb superfície de combustió
end

function [val, term, dir] = esdeveniments(~, s, y_end, Pc_fi)
% Atura la integració quan s'esgota el propergol o quan la pressió cau (tail-off amb residus)
val  = [s(1) - y_end; s(2) - Pc_fi];
term = [1; 1];
dir  = [1; -1];
end
