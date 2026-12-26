function grafics_motor(par, cfg, mot, sim, geo, dir_out)
% GRAFICS_MOTOR  Figures del gra i de la simulació (es desen en PDF a dir_out si s'indica).
if nargin < 6, dir_out = ''; end

% --- 1. Secció del gra i retrocés
f1 = figure('Name','Gra','Color','w','Position',[80 80 980 420]);
subplot(1,2,1); hold on; axis equal; box on;
R  = geo.gra.D_int/2;  h = geo.gra.h;
th = linspace(0, 2*pi, 200);
plot(R*cos(th)*1e3, R*sin(th)*1e3, 'k', 'LineWidth', 1.5);
nc  = numel(geo.contorns);
col = parula(max(nc,2));
for k = 1:nc
    B = geo.contorns{k};
    if isempty(B), continue; end
    X = (B(:,[1 3]) - 1)*h - R;  Y = (B(:,[2 4]) - 1)*h - R;
    lw = 0.5;  if k == 1, lw = 1.8; end
    plot(1e3*X', 1e3*Y', '-', 'Color', col(k,:), 'LineWidth', lw);
end
xlabel('x [mm]'); ylabel('y [mm]');
nom = geo.gra.def.tipus;
if strcmpi(nom, 'tub') && ~cfg.extrems_inhibits, nom = sprintf('BATES (%d segments)', cfg.N_segments); end
title(sprintf('%s: retrocés cada %.0f mm', nom, 1e3*mean(diff(geo.y_contorns))));
xlim(1e3*R*[-1.05 1.05]); ylim(1e3*R*[-1.05 1.05]);

subplot(1,2,2); hold on; grid on; box on;
[Ab, Vp] = area_combustio(geo, mot.L, cfg);
fb = 1 - Vp/Vp(1);                               % fracció de propergol cremat
viu = Ab > 0;
plot(fb(viu), Ab(viu)/Ab(1), '-', 'Color', [0 0.447 0.741], 'LineWidth', 1.5, 'DisplayName', 'Gra');
R1  = cfg.m0_vehicle/(cfg.m0_vehicle - mot.mp);
phi = linspace(0, 1, 50);
obj = (1 - phi*(1 - 1/R1)).^(1 - par.prop.n);  % Ab perquè F/m sigui constant (F ~ Pc ~ Ab^(1/(1-n)))
plot(phi, obj, 'k--', 'LineWidth', 1.2, 'DisplayName', 'Objectiu: acceleració constant');
xlabel('Fracció de propergol cremat [-]'); ylabel('A_b / A_{b,0} [-]');
title('Progressivitat del gra'); legend('Location','best');

% --- 2. Simulació
f2 = figure('Name','Simulació','Color','w','Position',[120 120 1000 650]);
subplot(2,2,1); plot(sim.t, sim.Pc/1e6, 'LineWidth', 1.5); grid on; hold on;
yline(par.req.Pc_lim/1e6, 'r--', 'MOT-01');
yline(par.req.Pc_lim/1e6/(1+par.req.marge_Pc), 'r:', 'amb marge');
xlabel('t [s]'); ylabel('P_c [MPa]'); title('Pressió de cambra');
subplot(2,2,2); plot(sim.t, sim.F/1e3, 'LineWidth', 1.5); grid on;
xlabel('t [s]'); ylabel('F [kN]'); title(sprintf('Empenyiment (I_t = %.0f kN s, I_{sp} = %.1f s)', sim.It/1e3, sim.Isp));
subplot(2,2,3); plot(sim.t, sim.a, 'LineWidth', 1.0, 'DisplayName', 'F/m'); grid on; hold on;
if isfield(sim, 'tr') && ~isempty(sim.tr)
    plot(sim.tr.t, sim.tr.a_sens, 'LineWidth', 1.5, 'DisplayName', '(F - D)/m');
end
yline(par.req.a_max, 'r--', 'MIS-04', 'HandleVisibility', 'off');
xlabel('t [s]'); ylabel('a [g_0]'); title('Acceleració que nota l''experiment'); legend('Location','best');
subplot(2,2,4);
if isfield(sim, 'tr') && ~isempty(sim.tr)
    yyaxis left;  plot(sim.tr.t, sim.tr.h/1e3, 'LineWidth', 1.5); ylabel('h [km]');
    yyaxis right; plot(sim.tr.t, sim.tr.Mach, 'LineWidth', 1.5); ylabel('Mach [-]');
    title('Ascens de l''etapa 1');
else
    plot(sim.t, sim.m, 'LineWidth', 1.5); ylabel('m [kg]'); title('Massa del vehicle');
end
grid on; xlabel('t [s]');

if ~isempty(dir_out)
    estil_figura(f1, 17.4, 7.5, fullfile(dir_out, 'fig_gra_retroces.pdf'), struct('imatge', true));
    estil_figura(f2, 17.4, 11, fullfile(dir_out, 'fig_srm_simulacio.pdf'));
end
end
