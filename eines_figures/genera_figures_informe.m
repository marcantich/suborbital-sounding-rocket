function genera_figures_informe(parts)
% GENERA_FIGURES_INFORME  Regenera totes les figures de l'informe amb l'estil únic (lib/estil_figura.m)
% i les copia a la carpeta de figures de l'informe.
%
%   parts : cel·la amb les parts a fer (per defecte totes)
%     'P1P2'  fase P1-P2 i atmosfera: codi congelat Codes/Codes/mission_Requirements (mateixes dades)
%     'it2'   repartiment de la iteració 2: codi congelat Codes/Codes/dimensionat_LRE (tarda uns minuts)
%     'it3'   vehicle final (iteració 3): resultats/ultim de CPC_integrat (motor, vehicle, vol, toveres)
%     'mc'    figures del Monte Carlo del vol final (copia de resultats/ultim/figures)
%     'CEA'   figures de CEA del motor sòlid, amb les dades de l'annex C de l'informe
%     'py'    figures de Python (repartiment de la iteració 1 i esquema de les etapes)
% El codi congelat es copia a una carpeta temporal: no es modifica ni se'n sobreescriuen els resultats.
if nargin < 1, parts = {'P1P2', 'it2', 'it3', 'gra', 'mc', 'CEA', 'py'}; end
aqui = fileparts(fileparts(mfilename('fullpath')));                 % CPC_integrat
codes = fileparts(aqui);
tex = fullfile(fileparts(codes), 'Propulsió_report', 'Propulsi-_project', 'Propulsió_project', 'figures');
F6 = fullfile(tex, '06_desenvolupament');  F11 = fullfile(tex, '11_annexos');
tmp = fullfile(tempdir, 'cpc_figures');
if exist(tmp, 'dir'), rmdir(tmp, 's'); end
mkdir(tmp);  out = fullfile(tmp, 'out');  mkdir(out);
set(0, 'DefaultFigureVisible', 'off');
lib = fullfile(aqui, 'lib');

%% P1-P2 i atmosfera (codi congelat, mateixes dades que l'informe)
if any(strcmp(parts, 'P1P2'))
    cc = fullfile(tmp, 'cc');  copyfile(fullfile(codes, 'Codes'), cc);
    mr = fullfile(cc, 'mission_Requirements');
    copyfile(fullfile(lib, 'estil_figura.m'), mr);  copyfile(fullfile(lib, 'a_latex.m'), mr);
    substitueix(fullfile(mr, 'mission_requirements.m'), { ...
        "out = fullfile(fileparts(mfilename('fullpath')), '..', '..', 'Propulsió_report', ...", "out = '" + out + "'; %", ...
        "               'Propulsi-_project', 'figures', '06_desenvolupament');", "", ...
        "exportgraphics(gcf, fullfile(out, 'fig_escombrat_hbo.png'), 'Resolution', 200);", "estil_figura(gcf, 17.4, 7.5, fullfile(out, 'fig_escombrat_hbo.pdf'));", ...
        "exportgraphics(gcf, fullfile(out, 'fig_perfil_vol.png'), 'Resolution', 200);", "estil_figura(gcf, 17.4, 8.5, fullfile(out, 'fig_perfil_vol.pdf'));"});
    substitueix(fullfile(mr, 'plot_angulos.m'), { ...
        "exportgraphics(gcf, fullfile(out, 'fig_angles.png'), 'Resolution', 200);", "estil_figura(gcf, 17.4, 8.5, fullfile(out, 'fig_angles.pdf'));"});
    substitueix(fullfile(mr, 'mapa_impacte.m'), { ...
        "exportgraphics(gcf, fullfile(out, 'fig_mapa_impacte.png'), 'Resolution', 200);", "estil_figura(gcf, 13, 11, fullfile(out, 'fig_mapa_impacte.png'));"});
    substitueix(fullfile(mr, 'plot_US_profile.m'), { ...
        "exportgraphics(fig, 'Perfil_Atmosferic_US76.pdf', 'ContentType', 'vector');", "estil_figura(fig, 17.4, 9, fullfile('" + out + "', 'atmosphere_profile.pdf'));", ...
        "exportgraphics(fig, 'Perfil_Atmosferic_US76.png', 'Resolution', 600);", ""});
    executa(fullfile(mr, 'mission_requirements.m'));  close all
    executa(fullfile(mr, 'plot_US_profile.m'));  close all
    copia(out, {'fig_escombrat_hbo.pdf', 'fig_perfil_vol.pdf', 'fig_angles.pdf'}, F6);   % el mapa de Monte Carlo de P1 ja no es fa servir
    copia(out, {'atmosphere_profile.pdf'}, F11);
end

%% Iteració 2: repartiment (codi congelat)
if any(strcmp(parts, 'it2'))
    cc = fullfile(tmp, 'cc2');  copyfile(fullfile(codes, 'Codes'), cc);
    lre = fullfile(cc, 'dimensionat_LRE');
    copyfile(fullfile(lib, 'estil_figura.m'), lre);  copyfile(fullfile(lib, 'a_latex.m'), lre);
    substitueix(fullfile(lre, 'escombrat_dv2.m'), { ...
        "exportgraphics(fR, fullfile(srm, 'resultats', 'fig_repartiment_iter2.pdf'), 'ContentType', 'vector');", ...
        "estil_figura(fR, 13, 7.5, fullfile('" + out + "', 'fig_repartiment_iter2.pdf'));"});
    executa(fullfile(lre, 'escombrat_dv2.m'));  close all
    copia(out, {'fig_repartiment_iter2.pdf'}, F6);
end

%% Iteració 3: vehicle final (CPC_integrat)
if any(strcmp(parts, 'it3'))
    addpath(genpath(aqui));  w = warning('off', 'all');  rmpath(genpath(fullfile(aqui, 'resultats')));  warning(w);
    R = load(fullfile(aqui, 'resultats', 'ultim', 'resultats.mat'));
    T = load(fullfile(aqui, 'resultats', 'ultim', 'toveres.mat'));
    veh = R.veh;
    grafics_motor(veh.par, veh.cfg, veh.mot, veh.sim_E1, veh.geo, out);
    pressupost_vehicle(veh.par, veh.mot, veh.p4, false, true);
    estil_figura(gcf, 17.4, 5, fullfile(out, 'fig_esquema_vehicle.pdf'));
    grafics_vol(R.vol, veh, R.mis, out);
    grafic_seleccio(T.toveres, out);
    close all
    movefile(fullfile(out, 'fig_gra_retroces.pdf'), fullfile(out, 'fig_srm_gra.pdf'));
    copia(out, {'fig_srm_gra.pdf', 'fig_srm_simulacio.pdf', 'fig_esquema_vehicle.pdf', 'fig_vol.pdf', ...
                'fig_mapa_impactes.png', 'fig_tov_seleccio.pdf'}, F6);
end

%% Estudi del gra del motor sòlid (comparació finocyl / estrella / BATES amb el vehicle final)
if any(strcmp(parts, 'gra'))
    addpath(genpath(aqui));  w = warning('off', 'all');  rmpath(genpath(fullfile(aqui, 'resultats')));  warning(w);
    R = load(fullfile(aqui, 'resultats', 'ultim', 'resultats.mat'), 'veh');
    figura_estudi_gra(R.veh, out);  close all
    copia(out, {'fig_srm_estudi_gra.pdf'}, F6);
    copyfile(fullfile(out, 'taula_estudi_gra.csv'), fullfile(aqui, 'resultats', 'ultim'));
end

%% Monte Carlo del vol final (figures generades per main_CPC a resultats/ultim/figures)
if any(strcmp(parts, 'mc'))
    fm = fullfile(aqui, 'resultats', 'ultim', 'figures');
    copia(fm, {'fig_mapa_montecarlo.png', 'fig_montecarlo.pdf'}, F6);
end

%% CEA del motor sòlid
if any(strcmp(parts, 'CEA'))
    addpath(lib);
    figures_cea(out);
    copia(out, {'fig_cea_solid_pc.pdf', 'fig_cea_solid_eps.pdf'}, F6);
end

%% Python (repartiment de la iteració 1 i esquema de les etapes)
if any(strcmp(parts, 'py'))
    ef = fullfile(aqui, 'eines_figures');
    R = load(fullfile(aqui, 'resultats', 'ultim', 'resultats.mat'));  v = R.veh;
    M = struct('ms1', v.E1.ms, 'mp1', v.E1.mp, 'ms2', v.E2.ms, 'mp2', v.E2.mp, 'mfl', v.m_fl, ...
               'dv1', v.dv_ideal - v.cv.dv2, 'dv2', v.cv.dv2, 'isp1', v.E1.Isp_vol, 'isp2', v.E2.Isp, ...
               'h_apog', R.mis.h_apog/1e3);
    fj = fullfile(out, 'masses_it3.json');  fid = fopen(fj, 'w');  fprintf(fid, '%s', jsonencode(M));  fclose(fid);
    e1 = system(sprintf('python "%s" "%s"', fullfile(ef, 'p4_iter1.py'), fullfile(out, 'fig_repartiment_dv.pdf')));
    e2 = system(sprintf('python "%s" "%s" "%s"', fullfile(ef, 'fig_esquema_etapes.py'), fullfile(out, 'fig_esquema_etapes.pdf'), fj));
    if e1 || e2, warning('genera_figures_informe: ha fallat algun script de Python.'); end
    copia(out, {'fig_repartiment_dv.pdf', 'fig_esquema_etapes.pdf'}, F6);
end
fprintf('Figures copiades a %s\n', tex);
end

function executa(f)
% Executa un script en un espai de treball propi (els scripts congelats fan "clear")
run(f);
end

function substitueix(fitxer, parelles)
t = fileread(fitxer);
for k = 1:2:numel(parelles)
    a = char(parelles{k});  b = char(parelles{k+1});
    if ~contains(t, a), error('genera_figures_informe: no es troba a %s:\n  %s', fitxer, a); end
    t = strrep(t, a, b);
end
f = fopen(fitxer, 'w', 'n', 'UTF-8');  fwrite(f, t, 'char');  fclose(f);
end

function copia(origen, noms, desti)
if ~exist(desti, 'dir'), mkdir(desti); end
for k = 1:numel(noms)
    f = fullfile(origen, noms{k});
    if isfile(f), copyfile(f, desti); fprintf('  %s -> %s\n', noms{k}, desti);
    else, warning('genera_figures_informe: no s''ha generat %s', noms{k}); end
end
end

function figures_cea(out)
% Dades de l'annex C de l'informe (CEA, equilibri desplaçat): taules tab:cea_solid_pc i tab:cea_solid_eps
Pc  = [2 3 5 7 10];
Tc  = [3338 3372 3413 3438 3463];  cs = [1619 1623 1627 1630 1632];  IspSL = [234.1 247.1 262.1 270.9 279.4];
eopt = [3.81 5.40 7.94 10.18 13.27];
ep  = [4 6 8 10 15 25 40];
SL  = [234.1 229.8 221.2 210.2 177.9 104.5 NaN;  245.7 246.9 243.8 238.4 219.8 174.2 98.5;
       255.1 260.7 262.1 261.1 253.6 230.2 187.9; 259.2 266.7 270.0 270.9 268.2 254.3 226.3;
       262.4 271.3 276.0 278.3 279.2 272.5 255.3];
sep = logical([0 0 0 1 1 1 1; 0 0 0 0 1 1 1; 0 0 0 0 0 1 1; 0 0 0 0 0 1 1; 0 0 0 0 0 0 1]);   % pe < 0.4 pa
VAC = [267.6 280.0 288.1 293.9 303.3 313.7 321.9; 268.0 280.4 288.5 294.3 303.7 314.0 322.1;
       268.5 280.9 289.0 294.7 304.1 314.3 322.4; 268.8 281.2 289.2 294.9 304.3 314.5 322.6;
       269.1 281.4 289.5 295.2 304.5 314.7 322.7];
blau = [0.00 0.45 0.74];
% Efecte de la pressió de cambra: tres eixos amb el mateix interval relatiu (-12 % a +10 % del valor a 5 MPa)
f = figure;  tl = tiledlayout(f, 1, 3, 'TileSpacing', 'compact');
dades = {Tc, 'T_c [K]', 'Temperatura de cambra'; cs, 'c^* [m/s]', 'Velocitat característica'; ...
         IspSL, 'I_{sp,SL} [s]', 'I_{sp} a nivell del mar, expansió òptima'};
for k = 1:3
    ax = nexttile(tl);  hold(ax, 'on');  grid(ax, 'on');
    y = dades{k,1};  y5 = y(Pc == 5);
    plot(ax, Pc, y, '-o', 'Color', blau, 'MarkerFaceColor', blau, 'LineWidth', 1.5, 'MarkerSize', 6);
    ylim(ax, y5*[0.88 1.10]);  xlim(ax, [1.5 10.5]);  set(ax, 'XTick', Pc);
    xlabel(ax, 'P_c [MPa]');  ylabel(ax, dades{k,2});  title(ax, dades{k,3});
end
estil_figura(f, 17.4, 5.5, fullfile(out, 'fig_cea_solid_pc.pdf'));
% Efecte de la relació d'àrees
f = figure;  tl = tiledlayout(f, 1, 2, 'TileSpacing', 'compact');
c = [linspace(0.65, 0.00, 5)' linspace(0.80, 0.30, 5)' linspace(0.95, 0.60, 5)'];
ax = nexttile(tl);  hold(ax, 'on');  grid(ax, 'on');
for i = 1:5
    y = SL(i,:);  yok = y;  yok(sep(i,:)) = NaN;  yko = y;  j = find(sep(i,:), 1);
    yko(1:max(j-2, 0)) = NaN;  if isempty(j), yko(:) = NaN; end
    plot(ax, ep, yko, '--', 'Color', c(i,:), 'LineWidth', 1.2, 'HandleVisibility', 'off');
    plot(ax, ep(sep(i,:)), y(sep(i,:)), 'o', 'Color', c(i,:), 'MarkerFaceColor', 'w', 'HandleVisibility', 'off');
    plot(ax, ep, yok, '-o', 'Color', c(i,:), 'MarkerFaceColor', c(i,:), 'LineWidth', 1.5, ...
         'DisplayName', sprintf('$P_c$ = %d MPa', Pc(i)));
    plot(ax, eopt(i), IspSL(i), 'p', 'Color', c(i,:), 'MarkerFaceColor', c(i,:), 'MarkerSize', 11, 'HandleVisibility', 'off');
end
set(ax, 'XScale', 'log', 'XTick', ep);  xlim(ax, [3.5 45]);  ylim(ax, [120 290]);
xlabel(ax, 'Relació d''àrees \epsilon = A_e/A_t');  ylabel(ax, 'I_{sp,SL} [s]');  title(ax, 'Nivell del mar');
legend(ax, 'Location', 'southwest');
ax = nexttile(tl);  hold(ax, 'on');  grid(ax, 'on');
for i = 1:5
    plot(ax, ep, VAC(i,:), '-o', 'Color', c(i,:), 'MarkerFaceColor', c(i,:), 'LineWidth', 1.5);
end
set(ax, 'XScale', 'log', 'XTick', ep);  xlim(ax, [3.5 45]);
xlabel(ax, 'Relació d''àrees \epsilon = A_e/A_t');  ylabel(ax, 'I_{sp} al buit [s]');  title(ax, 'Buit (les cinc corbes gairebé coincideixen)');
estil_figura(f, 17.4, 7, fullfile(out, 'fig_cea_solid_eps.pdf'));
end
