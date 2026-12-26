function [par, cfg, mot, sim, veh, p4, hist] = bucle_P4_P5(par, cfg, geo, pa_fun)
% BUCLE_P4_P5  Tanca el bucle entre el repartiment de masses (P4) i el motor (P5).
%
% Amb la forma del gra fixada (geo), cada passada:
%   1) reparteix les masses amb la Isp lliurada (i, si cfg.actualitza_eps, l'eps_s1 estimada);
%   2) redimensiona el motor per a la nova m_p (la longitud i la gola s'escalen; el gruix no canvia);
%   3) torna a simular i estima la massa inert.
% S'atura quan la Isp i l'eps_s1 deixen de variar.
if nargin < 4, pa_fun = []; end
Isp1 = par.req.Isp1;  eps1 = par.p4.eps1;
hist = zeros(0, 8);
for k = 1:cfg.max_iter_P4
    p4 = iteracio_P4(par, Isp1, eps1);
    par.req.mp1     = p4.mp1;
    cfg.m0_vehicle  = p4.m0;
    mot = dimensiona_motor(par, cfg, geo);
    sim = simula_amb_ascens(par, cfg, mot, geo, pa_fun);
    veh = pressupost_vehicle(par, mot, p4, false, false);
    hist(end+1,:) = [k, Isp1, eps1, p4.mp1, p4.m0, sim.Isp, acceleracio_criteri(cfg, sim), sim.Pc_max/1e6]; %#ok<AGROW>
    if strcmpi(cfg.Isp_P4, 'SL')                   % Isp a nivell del mar: el guany per altitud queda de marge
        sSL   = simula_motor(par, cfg, mot, geo, []);
        Isp_n = sSL.Isp;
    else                                           % Isp mitjana al llarg de l'ascens
        Isp_n = sim.Isp;
    end
    if cfg.actualitza_eps, eps_n = veh.eps1; else, eps_n = eps1; end
    if abs(Isp_n - Isp1)/Isp1 < 1e-3 && abs(eps_n - eps1) < 1e-3
        break
    end
    Isp1 = Isp_n;  eps1 = eps_n;
end
par.req.Isp1 = Isp1;  par.p4.eps1 = eps1;

fprintf('\n=== Bucle P4-P5 ===\n');
fprintf('  (Isp per a P4: %s)\n', cfg.Isp_P4);
fprintf('  pas  Isp1[s]  eps_s1   m_p1[kg]  m0[kg]   Isp_vol[s]  a_max[g0]  Pc_max[MPa]\n');
fprintf('  %3d  %7.1f  %6.3f  %8.1f  %7.1f  %9.1f  %9.2f  %10.2f\n', hist');
if k == cfg.max_iter_P4
    warning('bucle_P4_P5: no ha convergit en %d passades.', k);
end
end
