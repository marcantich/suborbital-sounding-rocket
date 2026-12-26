function T = detall_candidats(cands, dir_out, veh)
% DETALL_CANDIDATS  Malla fina (200) i corbes Pc(t), F(t), a(t) dels grans candidats del Pas 1.
%   cands: cell de structs amb camps nom, D, Pc_max, inh, Ns i els del gra (tipus, r_port, ...).
arrel = fileparts(fileparts(mfilename('fullpath')));
if nargin < 2, dir_out = fullfile(arrel, 'resultats', 'estudi_gra_pas1'); end
if ~exist(dir_out, 'dir'), mkdir(dir_out); end
if nargin < 3 || isempty(veh)              % per defecte, el vehicle de la iteració 3
    S = load(fullfile(arrel, 'resultats', 'ultim', 'resultats.mat'), 'veh');  veh = S.veh;
end
par = veh.par;  cfg0 = veh.cfg;  cfg0.N_malla = 200;
n = numel(cands);  R = nan(n, 17);  noms = strings(n,1);
fig = figure('Color','w','Position',[50 50 1300 800]);
for k = 1:n
    c = cands{k};  cfg = cfg0;  cfg.D = c.D;  cfg.Pc_max = c.Pc_max;
    cfg.extrems_inhibits = c.inh;  cfg.N_segments = c.Ns;
    def = cfg0.gra;  f = setdiff(fieldnames(c), {'nom','D','Pc_max','inh','Ns'});
    for q = 1:numel(f), def.(f{q}) = c.(f{q}); end
    cfg.gra = def;  noms(k) = c.nom;
    D_int = diametre_interior(par, cfg.D, cfg.Pc_max);
    geo = retroces_gra(genera_gra(def, D_int, 200), 1);
    mot = dimensiona_motor(par, cfg, geo);
    sim = simula_amb_ascens(par, cfg, mot, geo, []);
    % Combustió principal: des que Pc arriba al 95 % de la quasi estacionària fins que el front toca la carcassa
    p = par.prop;  Ab = area_combustio(geo, mot.L, cfg, sim.y);
    Pqs = (mot.rho*p.a*p.cstar*Ab/(mot.At*p.p0^p.n)).^(1/(1-p.n));
    i0 = find(sim.Pc >= 0.95*Pqs & Pqs > 0, 1);
    iw = find(sim.y >= geo.y_web, 1);  if isempty(iw), iw = find(Ab > 0, 1, 'last'); end
    pr = i0:iw;
    q = 0.5*rho_atm(max(sim.tr.h(:)',0))'.*sim.tr.v.^2;
    R(k,:) = [cfg.D, cfg.Pc_max/1e6, max(sim.a), max(sim.a_sens), sim.Pc_max/1e6, min(sim.Pc(pr))/1e6, ...
              sim.Pc_mitja/1e6, mot.J, 100*sim.f_residual, mot.L, sim.Isp, sim.It/1e3, sim.t_accio, ...
              sim.t(iw) - sim.t(i0), max(q)/1e3, 1e3*mot.Dt, ...
              100*trapz(sim.t, sim.mdot.*(sim.Pc >= 1.5e6))/trapz(sim.t, sim.mdot)];
    subplot(2,2,1); hold on; plot(sim.t, sim.Pc/1e6, 'DisplayName', c.nom);
    subplot(2,2,2); hold on; plot(sim.t, sim.F/1e3, 'DisplayName', c.nom);
    subplot(2,2,3); hold on; plot(sim.t, sim.a, 'DisplayName', c.nom);
    subplot(2,2,4); hold on; plot(geo.y*1e3, area_combustio(geo, mot.L, cfg)/max(area_combustio(geo, mot.L, cfg)), 'DisplayName', c.nom);
end
subplot(2,2,1); ylabel('P_c [MPa]'); xlabel('t [s]'); yline(1.5, 'k:'); grid on; legend('Location','best','FontSize',7);
subplot(2,2,2); ylabel('F [kN]'); xlabel('t [s]'); grid on;
subplot(2,2,3); ylabel('F/m [g_0] (sense arrossegament)'); xlabel('t [s]'); yline(10, 'r--'); grid on;
subplot(2,2,4); ylabel('A_b / A_{b,max}'); xlabel('y [mm]'); grid on;
exportgraphics(fig, fullfile(dir_out, 'detall_candidats.png'), 'Resolution', 130);
T = array2table(R, 'VariableNames', {'D_m','Pcmax_obj_MPa','a_sense_D_g0','a_amb_D_g0','Pc_max_MPa', ...
    'Pc_min_princ_MPa','Pc_mitja_MPa','J','residual_pct','L_gra_m','Isp_vol_s','It_kNs','t_accio_s', ...
    't_princ_s','q_max_kPa','Dt_mm','pct_mp_Pc_1p5'});
T.gra = noms;  T = movevars(T, 'gra', 'Before', 1);
writetable(T, fullfile(dir_out, 'detall_candidats.csv'));
disp(T);
end
