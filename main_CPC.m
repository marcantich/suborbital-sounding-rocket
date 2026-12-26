%% CPC — CODI INTEGRAT DEL VEHICLE (P1 -> P2 -> P4 -> P5 líquid -> P5 sòlid -> P6 vol)
%
% Únic punt d'entrada. Executeu-lo SECCIÓ A SECCIÓ (Ctrl+Enter) o sencer.
% Les dades d'entrada només són a config/:
%   config_missio.m    requisits i hipòtesis de P1-P2
%   config_vehicle.m   decisions de disseny (Delta v, repartiment, diàmetres, Pc, gra, toveres)  <- per iterar a mà
%   config_vol.m       simulació de vol (guiat, coast, apagada de l'etapa 2, Cd(M), paracaigudes, Monte Carlo)
%   entrades_liq.m     dades fixes del motor líquid      parametres_solid.m  dades fixes del motor sòlid
% Cada execució desa els resultats a resultats/<data>_<nom>/ (i una còpia a resultats/ultim/):
%   fitxa_vehicle.md (el vehicle), informe_vol.md (la verificació), figures, SRM_E1.eng, *.mat
%
% Seqüència:
%   mis = fase_P1_P2(cm)          -> h_apog, apuntat, Delta v_ideal
%   veh = dissenya_vehicle(cv,mis) -> etapa 2 (tanca_etapa2_fn), etapa 1 (bucle P4-P5), pressupost
%   vol = simula_vol(veh,cf,mis)   -> trajectòria completa;  ver = verifica_vol(vol,veh,mis)
%   (opcional) montecarlo_vol, itera_disseny (iteració 3 automàtica)

clear; clc; close all;
aqui = fileparts(mfilename('fullpath'));
addpath(genpath(aqui));
w = warning('off', 'all');  rmpath(genpath(fullfile(aqui, 'resultats')));  warning(w);   % resultats no és codi

%% 1. CONFIGURACIÓ
cm = config_missio();
cv = config_vehicle();
cf = config_vol();
dir_res = fullfile(aqui, 'resultats', [char(datetime('now', 'Format', 'yyyyMMdd_HHmm')) '_' cv.nom]);
if ~exist(dir_res, 'dir'), mkdir(dir_res); end
cm.dir_figures = fullfile(dir_res, 'figures_P1_P2');

%% 2. P1-P2: REQUISITS DE LA MISSIÓ I PRESSUPOST DE DELTA V
mis = fase_P1_P2(cm);

%% 3. P4-P5: DISSENY DEL VEHICLE (etapa 2 -> etapa 1 -> masses i longituds)
veh = dissenya_vehicle(cv, mis);
escriu_fitxa(veh, dir_res);
grafics_motor(veh.par, veh.cfg, veh.mot, veh.sim_E1, veh.geo, fullfile(dir_res, 'figures'));
exporta_resultats(veh.par, veh.cfg, veh.mot, veh.sim_E1, veh.pv, veh.p4, dir_res);
pressupost_vehicle(veh.par, veh.mot, veh.p4, false, true);
estil_figura(gcf, 17.4, 5, fullfile(dir_res, 'figures', 'fig_esquema_vehicle.pdf'));

%% 4. P6: SIMULACIÓ I VERIFICACIÓ DEL VOL
vol = simula_vol(veh, cf, mis);
ver = verifica_vol(vol, veh, mis);
grafics_vol(vol, veh, mis, fullfile(dir_res, 'figures'));
mc = [];

%% 4b. (OPCIONAL) ESTUDI DE TOVERES (MOT-02): fitxa_toveres.md i figures fig_tov_*
fer_toveres = true;                 % false: se salta. No canvia el disseny: la tria s'escriu a config_vehicle.m
if fer_toveres
    toveres = estudi_toveres(veh, vol, cf, mis, dir_res);
    save(fullfile(dir_res, 'toveres.mat'), 'toveres');
end

%% 5. (OPCIONAL) MONTE CARLO
fer_montecarlo = true;              % false: se salta (tarda uns minuts amb cf.mc.N = 200 vols)
if fer_montecarlo
    mc = montecarlo_vol(veh, cf, mis, cf.mc.N);
    grafics_montecarlo(mc, vol, veh, mis, fullfile(dir_res, 'figures'));
end

%% 6. INFORME I DESAT
escriu_informe_vol(veh, vol, ver, cf, mis, dir_res, mc);
save(fullfile(dir_res, 'resultats.mat'), 'cm', 'cv', 'cf', 'mis', 'veh', 'vol', 'ver', 'mc');
ultim = fullfile(aqui, 'resultats', 'ultim');
if exist(ultim, 'dir'), rmdir(ultim, 's'); end
copyfile(dir_res, ultim);
fprintf('\nResultats a %s\n', dir_res);

%% 7. ITERACIÓ 3 AUTOMÀTICA (només en mode 'manual'; en mode 'optimitzat' ja s'usa el resultat desat)
% Busca el Delta v_ideal que fa arribar a l'objectiu i, per a cada combinació, redimensiona i verifica.
% El millor disseny es desa a config/millor_disseny.mat. Per fer-lo servir: cv.mode = 'optimitzat' a
% config_vehicle.m i tornar a executar. Tarda uns minuts: poseu fer_iteracio = false si no la voleu.
fer_iteracio = false;
if fer_iteracio && strcmpi(cv.mode, 'manual')
    opc = struct('D1', [0.40 0.45], 'dv2', [900 1100 1300], 'Pc_max', 2.5e6, 'repartiment', 'dv2_fix', ...
                 'objectiu', 'apogeu', ...    % 'apogeu' (P1) | 't_ug' (60 s reals amb a < 1e-3 g0)
                 'tol_m0', 0.01);             % dissenys a menys d'un 1 % de la m0 mínima = empat: es tria el més curt
    it3 = itera_disseny(mis, cv, cf, opc);
    disp(it3.taula)
    save(fullfile(dir_res, 'iteracio.mat'), 'it3', 'opc');
    copyfile(fullfile(dir_res, 'iteracio.mat'), ultim);
    f_millor = fullfile(aqui, 'config', 'millor_disseny.mat');
    if ~isempty(it3.millor)
        millor = it3.millor;  objectiu = opc.objectiu;  data = char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm'));
        save(f_millor, 'millor', 'objectiu', 'data');
        fprintf('Millor disseny desat a %s\n  -> poseu cv.mode = ''optimitzat'' a config_vehicle.m per fer-lo servir.\n', f_millor);
    else
        fprintf('No s''ha trobat cap disseny que compleixi: no es desa res');
        if isfile(f_millor), fprintf(' (es conserva el millor_disseny.mat anterior)'); end
        fprintf('.\n');
    end
end

%% 8. (OPCIONAL) VALIDACIÓ DEL SIMULADOR
% valida_simulador(veh, cf, mis);
