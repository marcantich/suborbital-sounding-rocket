function veh = dissenya_vehicle(cv, mis, mostra)
% DISSENYA_VEHICLE  Pipeline P4 -> P5 líquid -> P5 sòlid -> pressupost, sense còpies manuals de valors.
%
%   cv  : config_vehicle()      mis : fase_P1_P2(config_missio())
%   veh : struct amb tot el vehicle (el que llegeixen escriu_fitxa.m i simula_vol.m)
%
% Ordre (de dalt a baix, com a l'informe):
%   1. Etapa 2: tanca_etapa2_fn (Tsiolkovsky <-> dimensiona_liq) per al Delta v2 triat.
%   2. Etapa 1: retrocés del gra i bucle P4-P5 (Tsiolkovsky <-> simulació del motor sòlid).
%   3. Pressupost de masses i longituds (pressupost_vehicle).
if nargin < 3, mostra = true; end

%% 0. Paràmetres del sòlid + valors que vénen de P1-P2 i de config_vehicle
par = calibra_cea(parametres_solid(), false);
if ischar(cv.dv_ideal), par.p4.dv_ideal = mis.dv_ideal; else, par.p4.dv_ideal = cv.dv_ideal; end
par.p4.dv2   = cv.dv2;
par.p4.m_fl  = cv.m_fl;
par.p4.eps1  = cv.eps1_P4;
par.p4.eps2  = 0.55;                      % valor inicial del bucle de l'etapa 2
par.req.Isp1 = cv.Isp1_P4;
par.req.mp1  = NaN;                       % el posa el bucle P4-P5
par.tray.elev = mis.alpha;                % elevació de l'apuntat de P1
par.veh = struct('D2', cv.D2, 'L_E2', NaN, 'L_transicio', cv.L_transicio, 'L_interetapa', cv.L_interetapa, ...
                 'L_capsula', cv.L_capsula, 'f_ogiva', cv.f_ogiva);

%% 0b. Perfil de les toveres ('conica' per defecte | 'campana'): massa, longitud i divergència
ct = config_toveres();
par.tov.campana = ct.campana;
if isfield(cv, 'perfil_tov1'), par.tov.perfil = cv.perfil_tov1; else, par.tov.perfil = 'conica'; end
c1 = contorn_tovera(1, cv.eps_tov1, par.tov);      % k_lambda no depèn del diàmetre de gola
par.eta.CF = par.eta.CF*c1.k_lambda;               % eta_CF ja inclou la divergència del con de 15 graus
if strcmpi(par.tov.perfil, 'campana') && ~strcmpi(cv.eps_regla, 'fixa')
    warning('dissenya_vehicle: amb campana al sòlid, poseu cv.eps_regla = ''fixa'' (la divergència es calcula amb cv.eps_tov1).');
end

%% 1. Etapa 2 (motor líquid)
in = entrades_liq();
in.pell.D = cv.D2;
in.tb     = cv.tb2;
in.tov.campana = ct.campana;
if isfield(cv, 'perfil_tov2'), in.tov.perfil = cv.perfil_tov2; else, in.tov.perfil = 'conica'; end
c2 = contorn_tovera(1, cv.eps_tov2, in.tov);
if abs(cv.eps_tov2 - in.eps) > 1e-9 || abs(c2.k_lambda - 1) > 1e-12   % Isp escalada amb el CF ideal al buit (gamma constant)
    in.Isp = in.Isp*CF_ideal(in.gamma, cv.eps_tov2, in.Pc, 0)/CF_ideal(in.gamma, in.eps, in.Pc, 0)*c2.k_lambda;
    in.eps = cv.eps_tov2;
end
[~, in, eps2, hist2] = tanca_etapa2_fn(cv.dv2, par, in, mostra);
in.mostra = false;
liq = dimensiona_liq(in);
par.p4.eps2 = eps2;
par.p4.Isp2 = in.Isp;
par.veh.L_E2 = liq.L_pell;

%% 2. Etapa 1 (motor sòlid)
cfg = struct('D', cv.D1, 'Pc_max', cv.Pc_max, 'gra', cv.gra, 'N_malla', cv.N_malla, ...
    'extrems_inhibits', cv.extrems_inhibits, 'N_segments', cv.N_segments, 'eps_regla', cv.eps_regla, ...
    'h_disseny', cv.h_disseny, 'eps', cv.eps_tov1, 'V_extra', cv.V_extra, 'dt', cv.dt, ...
    'model_ascens', true, 'passades_ascens', 3, 'a_amb_arrossegament', true, 'Isp_P4', 'vol', ...
    'actualitza_eps', cv.actualitza_eps1, 'max_iter_P4', 15, 'dt_valida', 0.5, 'dir_resultats', '');
[D_int, ~] = diametre_interior(par, cfg.D, cfg.Pc_max);
geo = retroces_gra(genera_gra(cfg.gra, D_int, cfg.N_malla), 1);
p4  = iteracio_P4(par);  cfg.m0_vehicle = p4.m0;
if mostra
    [par, cfg, mot, sim, ~, p4, hist1] = bucle_P4_P5(par, cfg, geo, []);
else
    evalc('[par, cfg, mot, sim, ~, p4, hist1] = bucle_P4_P5(par, cfg, geo, []);');
end
ver_mot = verifica_motor(par, cfg, mot, sim, geo, mostra);
sSL = simula_motor(par, cfg, mot, geo, []);   % història de la cambra (Pc, cabal): no depèn de l'altitud

%% 3. Pressupost de masses i longituds
pv = pressupost_vehicle(par, mot, p4, mostra, false);

%% 4. Struct del vehicle per al simulador
E1.D = cv.D1;  E1.A = pi*cv.D1^2/4;
E1.t = sSL.t;  E1.Pc = sSL.Pc;  E1.mdot = sSL.mdot;
E1.At = mot.At;  E1.eps = mot.eps;  E1.Ae = mot.Ae;  E1.De = mot.De;  E1.Dt = mot.Dt;
E1.mp = mot.mp;  E1.m_exp = sSL.m_exp;  E1.m_res = mot.mp - sSL.m_exp;
E1.ms_P4 = p4.ms1;  E1.ms_pressupost = pv.ms1;
if strcmpi(cv.massa_E1_vol, 'pressupost'), E1.ms = pv.ms1; else, E1.ms = p4.ms1; end
E1.L = pv.L_motor + cv.L_interetapa;           % el que cau a la separació 1 (motor + interetapa)
E1.Isp_vol = sim.Isp;  E1.Isp_SL = sSL.Isp;

E2.D = cv.D2;  E2.A = pi*cv.D2^2/4;
E2.F_vac = in.F;  E2.mdot = liq.mdot;  E2.tb = in.tb;  E2.Isp = in.Isp;
E2.Ae = liq.Ae;  E2.pe = liq.Pe;  E2.mp = liq.mp2;  E2.ms = liq.ms2;  E2.L = liq.L_E2;

veh.nom = cv.nom;  veh.cv = cv;  veh.par = par;  veh.cfg = cfg;  veh.in = in;  veh.liq = liq;
veh.mot = mot;  veh.sim_E1 = sim;  veh.sim_E1_SL = sSL;  veh.geo = geo;  veh.p4 = p4;  veh.pv = pv;
veh.ver_motor = ver_mot;  veh.hist_E2 = hist2;  veh.hist_E1 = hist1;
veh.E1 = E1;  veh.E2 = E2;
veh.m_fl = cv.m_fl;
veh.mE2  = E2.mp + E2.ms;                          % etapa 2 plena
veh.m0   = veh.m_fl + veh.mE2 + E1.mp + E1.ms;     % massa a l'enlairament del SIMULADOR
veh.m0_P4 = p4.m0;
veh.dv_ideal = par.p4.dv_ideal;
veh.L_total = pv.L_total;  veh.trams = pv.trams;

if mostra
    fprintf('\n=== Vehicle "%s" ===\n', cv.nom);
    fprintf('  Delta v_ideal = %.1f m/s (dv1 = %.1f, dv2 = %.1f)\n', veh.dv_ideal, veh.dv_ideal - cv.dv2, cv.dv2);
    fprintf('  Etapa 2: eps_s2 = %.4f, m_p2 = %.2f kg, m_s2 = %.2f kg, F2 = %.2f kN, L = %.2f m\n', eps2, E2.mp, E2.ms, E2.F_vac/1e3, liq.L_pell);
    fprintf('  Etapa 1: m_p1 = %.1f kg, Isp = %.1f s, a_max = %.2f g0, J = %.2f\n', E1.mp, E1.Isp_vol, max(sim.a_sens), mot.J);
    fprintf('  m0 (P4) = %.1f kg | m0 al simulador = %.1f kg (massa inert E1: %s, %.1f kg) | L = %.2f m\n', ...
            p4.m0, veh.m0, cv.massa_E1_vol, E1.ms, veh.L_total);
end
end
