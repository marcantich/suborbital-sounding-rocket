function mot = dimensiona_motor(par, cfg, geo)
% DIMENSIONA_MOTOR  Fixa automàticament la longitud del gra, la gola i la tovera.
%
%   Longitud L : la que dona la massa de propergol demanada, m_p = rho A0 L.
%   Gola At    : la que fa que la pressió quasi estacionària màxima sigui cfg.Pc_max.
%                En equilibri, el cabal generat iguala el que surt per la gola,
%                rho Ab a (Pc/p0)^n = Pc At / c*   =>   At = rho a c* Ab_max / (p0^n Pc_max^(1-n))
%   Tovera eps : segons cfg.eps_regla ('optima_SL', 'optima_h' o 'fixa').

p   = par.prop;
rho = p.rho_teo*p.f_rho;
mp  = par.req.mp1;

L = mp/(rho*geo.A0);
[Ab, ~] = area_combustio(geo, L, cfg);
Abmax = max(Ab);
At  = rho*p.a*p.cstar*Abmax/(p.p0^p.n * cfg.Pc_max^(1-p.n));

% Pressió quasi estacionària al llarg del retrocés
Pc_qs = (rho*p.a*p.cstar*Ab/(At*p.p0^p.n)).^(1/(1-p.n));
viu   = Ab > 0.05*Abmax;
Pc_m  = mean(Pc_qs(viu));

gn = p.gamma_n;
switch lower(cfg.eps_regla)
    case 'optima_sl'
        eps = eps_de_pr(gn, par.pa_SL/Pc_m);
    case 'optima_h'
        eps = eps_de_pr(gn, pressio_ISA(cfg.h_disseny)/Pc_m);
    case 'fixa'
        eps = cfg.eps;
    otherwise
        error('dimensiona_motor: regla d''eps desconeguda');
end

[~, t_carc, MEOP] = diametre_interior(par, cfg.D, cfg.Pc_max);

mot.D       = cfg.D;
mot.D_int   = geo.gra.D_int;
mot.t_carc  = t_carc;
mot.MEOP    = MEOP;
mot.L       = L;
mot.mp      = mp;
mot.rho     = rho;
mot.At      = At;
mot.Dt      = sqrt(4*At/pi);
mot.eps     = eps;
mot.Ae      = eps*At;
mot.De      = sqrt(4*mot.Ae/pi);
mot.Abmax   = Abmax;
mot.Kn      = [min(Ab(viu)) max(Ab)]/At;
mot.Pc_qs_mitja = Pc_m;
mot.J       = At/geo.A_port0;          % relació gola / canal inicial (combustió erosiva si és gran)
mot.extrems_inhibits = cfg.extrems_inhibits;
end
