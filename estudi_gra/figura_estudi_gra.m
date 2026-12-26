function T = figura_estudi_gra(veh, dir_out)
% FIGURA_ESTUDI_GRA  Figura de l'informe: comparació de grans amb el vehicle final (mateixa m_p1, m0 i tovera).
%   (a) Ab/Ab0 en funció del propergol cremat, amb el gra d'acceleració constant
%   (b) Pc(t), amb el llindar d'1.5 MPa de la combustió de l'alumini
%   (c) F/m(t) sense arrossegament, amb el límit de MIS-04
% Torna la taula de mètriques (també a dir_out/taula_estudi_gra.csv).
if ~exist(dir_out, 'dir'), mkdir(dir_out); end
par = veh.par;  cfg0 = veh.cfg;  cfg0.N_malla = 200;
c = {struct('nom', 'Finocyl (6 ranures)', 'Pc', 2.5e6, 'inh', true, 'Ns', 1, 'g', ...
            struct('tipus','finocyl','r_nucli',0.30,'N',6,'r_ranura',0.60,'amp_ranura',0.08)), ...
     struct('nom', 'Estrella (8 puntes)', 'Pc', 2.5e6, 'inh', true, 'Ns', 1, 'g', ...
            struct('tipus','estrella','N',8,'r_punta',0.75,'r_vall',0.25)), ...
     struct('nom', 'BATES, 2 segments (triat)', 'Pc', 2.75e6, 'inh', false, 'Ns', 2, 'g', ...
            struct('tipus','tub','r_port',0.55))};
col = [0.85 0.33 0.10; 0.47 0.67 0.19; 0.00 0.45 0.74];
f = figure;  tl = tiledlayout(f, 1, 3, 'TileSpacing', 'compact');
a1 = nexttile(tl); hold(a1,'on'); grid(a1,'on');
a2 = nexttile(tl); hold(a2,'on'); grid(a2,'on');
a3 = nexttile(tl); hold(a3,'on'); grid(a3,'on');
R = nan(numel(c), 11);
for k = 1:numel(c)
    cfg = cfg0;  cfg.Pc_max = c{k}.Pc;  cfg.extrems_inhibits = c{k}.inh;  cfg.N_segments = c{k}.Ns;
    def = cfg0.gra;  fn = fieldnames(c{k}.g);
    for q = 1:numel(fn), def.(fn{q}) = c{k}.g.(fn{q}); end
    cfg.gra = def;
    D_int = diametre_interior(par, cfg.D, cfg.Pc_max);
    geo = retroces_gra(genera_gra(def, D_int, cfg.N_malla), 1);
    mot = dimensiona_motor(par, cfg, geo);
    sim = simula_amb_ascens(par, cfg, mot, geo, []);
    [Ab, Vp] = area_combustio(geo, mot.L, cfg);
    fb = 1 - Vp/Vp(1);  viu = Ab > 0;
    plot(a1, fb(viu), Ab(viu)/Ab(1), '-', 'Color', col(k,:), 'LineWidth', 1.6, 'DisplayName', c{k}.nom);
    plot(a2, sim.t, sim.Pc/1e6, '-', 'Color', col(k,:), 'LineWidth', 1.6, 'HandleVisibility', 'off');
    plot(a3, sim.t, sim.a, '-', 'Color', col(k,:), 'LineWidth', 1.6, 'HandleVisibility', 'off');
    p = par.prop;  Abt = area_combustio(geo, mot.L, cfg, sim.y);
    Pqs = (mot.rho*p.a*p.cstar*Abt/(mot.At*p.p0^p.n)).^(1/(1-p.n));
    i0 = find(sim.Pc >= 0.95*Pqs & Pqs > 0, 1);
    iw = find(sim.y >= geo.y_web, 1);  if isempty(iw), iw = find(Abt > 0, 1, 'last'); end
    f15 = 100*trapz(sim.t, sim.mdot.*(sim.Pc >= 1.5e6))/trapz(sim.t, sim.mdot);
    R(k,:) = [c{k}.Pc/1e6, max(Ab(viu))/Ab(1), max(sim.a), max(sim.a_sens), min(sim.Pc(i0:iw))/1e6, f15, ...
              mot.J, 100*sim.f_residual, sim.Isp, sim.t_accio, sim.F_max/1e3];
end
R1  = cfg0.m0_vehicle/(cfg0.m0_vehicle - par.req.mp1);
phi = linspace(0, 1, 50);
plot(a1, phi, (1 - phi*(1 - 1/R1)).^(1 - par.prop.n), 'k--', 'LineWidth', 1.1, 'DisplayName', 'Acceleració constant');
xlabel(a1, 'Fracció de propergol cremat [-]');  ylabel(a1, 'A_b / A_{b,0} [-]');  title(a1, '(a) Progressivitat');
legend(a1, 'Location', 'southwest');  ylim(a1, [0.5 1.6]);
yline(a2, 1.5, 'k:', 'HandleVisibility', 'off');
xlabel(a2, 't [s]');  ylabel(a2, 'P_c [MPa]');  title(a2, '(b) Pressió de cambra');
yline(a3, 10, 'r--', 'HandleVisibility', 'off');
xlabel(a3, 't [s]');  ylabel(a3, 'F/m [g_0]');  title(a3, '(c) Acceleració sense arrossegament');
estil_figura(f, 17.4, 6.5, fullfile(dir_out, 'fig_srm_estudi_gra.pdf'));
T = array2table(R, 'VariableNames', {'Pc_max_MPa','Abmax_Ab0','a_sense_D_g0','a_amb_D_g0','Pc_min_princ_MPa', ...
    'pct_mp_Pc_1p5','J','residual_pct','Isp_vol_s','t_accio_s','F_max_kN'});
T.gra = cellfun(@(s) s.nom, c, 'UniformOutput', false)';  T = movevars(T, 'gra', 'Before', 1);
writetable(T, fullfile(dir_out, 'taula_estudi_gra.csv'));
disp(T);
end
