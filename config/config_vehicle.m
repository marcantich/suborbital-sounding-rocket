function cv = config_vehicle()
% CONFIG_VEHICLE  Decisions de disseny del vehicle (fases P4-P5). AQUÍ es toca per iterar a mà.
% Valors per defecte = iteració 2 de l'informe (apartat 7.4.2). Les dades fixes dels motors són a
% entrades_liq.m (líquid) i parametres_solid.m (sòlid); aquí només hi ha el que és una tria.

cv.nom  = 'iteracio3';              % nom del cas (carpeta de resultats)
cv.mode = 'optimitzat';                 % 'manual'    : es fan servir els valors escrits en aquest fitxer
                                    % 'optimitzat': dv_ideal, dv2, D1 i Pc_max surten del millor disseny de la
                                    %    iteració automàtica (config/millor_disseny.mat, el desa main_CPC, secció 7);
                                    %    la resta de valors continuen sent els d'aquest fitxer

%% Repartiment per etapes (P4)
cv.dv_ideal = 'P2';                 % [m/s] 'P2' = el de fase_P1_P2 (2193.6 m/s) | un número = fixat a mà
cv.dv2      = 900;                  % [m/s] Delta v assignat a l'etapa 2
cv.m_fl     = 60;                   % [kg]  càpsula (H-03)
cv.eps1_P4  = 0.30;                 % [-]   índex estructural de l'etapa 1 al repartiment (REXUS / VSB-30)
cv.Isp1_P4  = 241;                  % [s]   Isp inicial de l'etapa 1 (iteració 1); el bucle P4-P5 la substitueix
cv.actualitza_eps1 = true;          % true: el bucle P4-P5 fa servir l'eps_s1 del pressupost de masses (desglossat)
cv.massa_E1_vol = 'pressupost';     % massa inert de l'etapa 1 al SIMULADOR: 'P4' (eps1_P4) | 'pressupost' (calculada)

%% Etapa 2: motor líquid (P5)
cv.D2       = 0.35;                 % [m] diàmetre de l'etapa 2 i de la càpsula
cv.tb2      = 21.4;                 % [s] temps de combustió de l'etapa 2 (iteració 1)
cv.eps_tov2 = 25;% [-] relació d'àrees de la tovera (estudi de toveres: màxim Delta v; abans 15).
                                    %     Si no és 15, l'Isp s'escala amb el CF ideal

%% Etapa 1: motor sòlid (P5)
cv.D1       = 0.45;                 % [m]  diàmetre exterior del motor = de l'etapa 1
cv.Pc_max   = 2.75e6;               % [Pa] pressió de cambra màxima objectiu
cv.gra.tipus      = 'tub';          % 'tub' | 'finocyl' | 'estrella' | 'imatge' (vegeu genera_gra.m)
                                    % Gra triat (2026-12-01): BATES de 2 segments, port 0.55 R (no progressiu)
cv.gra.r_nucli    = 0.30;
cv.gra.N          = 6;
cv.gra.r_ranura   = 0.60;
cv.gra.amp_ranura = 0.080;
cv.gra.r_punta    = 0.75;
cv.gra.r_vall     = 0.30;
cv.gra.r_port     = 0.55;
cv.gra.fitxer     = '';             % només per a 'imatge'
cv.N_malla          = 200;
cv.extrems_inhibits = false;        % les cares dels segments cremen (extensió BATES d'area_combustio.m)
cv.N_segments       = 2;
cv.eps_regla        = 'fixa';       % tovera del sòlid: 'optima_SL' | 'optima_h' (cv.h_disseny) | 'fixa' (cv.eps_tov1)
cv.h_disseny        = 5000;
cv.eps_tov1         = 4.4;          % [-] estudi de toveres: màxim impuls total (abans 'optima_SL', eps = 3.41)
cv.perfil_tov1      = 'conica';     % perfil de les toveres: 'conica' | 'campana' (tria: P5_tovera/estudi_toveres)
cv.perfil_tov2      = 'campana';
cv.V_extra          = 0;
cv.dt               = 0.02;

%% Vehicle: longituds que no surten del càlcul [estimacions]
cv.L_transicio  = 0.25;             % [m] tronc de con de D1 a D2
cv.L_interetapa = 0.30;             % [m]
cv.L_capsula    = 1.20;             % [m] càrrega útil + recuperació (part cilíndrica)
cv.f_ogiva      = 3.0;              % [-] L_ogiva = f_ogiva * D2

%% Mode optimitzat: substitueix les quatre variables de disseny pel millor disseny desat (no toqueu aquest bloc)
switch lower(cv.mode)
    case 'manual'
    case 'optimitzat'
        cv = aplica_millor(cv);
    otherwise
        error('config_vehicle: cv.mode ha de ser ''manual'' o ''optimitzat'' (és ''%s'').', cv.mode);
end
end

function cv = aplica_millor(cv)
f = fullfile(fileparts(mfilename('fullpath')), 'millor_disseny.mat');
if ~isfile(f)
    warning(['config_vehicle: mode ''optimitzat'' però encara no hi ha cap millor disseny (%s). ' ...
             'Es fan servir els valors MANUALS. Executeu main_CPC en mode ''manual'' amb la secció 7.'], f);
    cv.mode = 'manual';
    return
end
s = load(f);  m = s.millor;
vars = {'dv_ideal', 'dv2', 'D1', 'Pc_max'};
for k = 1:numel(vars), cv.(vars{k}) = m.(vars{k}); end
cv.nom = [cv.nom '_opt'];
fprintf('\nconfig_vehicle: MODE OPTIMITZAT (desat el %s, objectiu ''%s'')\n', s.data, s.objectiu);
fprintf('   dv_ideal = %.1f m/s | dv2 = %.0f m/s | D1 = %.3f m | Pc_max = %.2f MPa\n', ...
        cv.dv_ideal, cv.dv2, cv.D1, cv.Pc_max/1e6);
% Avís si s'ha canviat alguna altra decisió des que es va optimitzar
altres = setdiff(fieldnames(cv), [vars, {'nom', 'mode'}]);
canviats = altres(cellfun(@(c) ~isfield(m, c) || ~isequal(cv.(c), m.(c)), altres));
if ~isempty(canviats)
    warning(['config_vehicle: des de l''optimització han canviat: %s. El millor disseny pot no ser-ho ja: ' ...
             'torneu a executar la iteració (mode ''manual'').'], strjoin(canviats', ', '));
end
end
