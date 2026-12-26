function cm = config_missio()
% CONFIG_MISSIO  Requisits de la missió i hipòtesis de les fases P1-P2 (enginyeria conceptual).
% És el bloc "0. INPUTS" de l'antic mission_requirements.m. Si canvieu res d'aquí, canvia el
% Delta v_ideal i, per tant, tot el vehicle (config_vehicle.m pot fixar-lo a mà si es vol).

%% Constants
cm.g0   = 9.80665;          % [m/s^2]
cm.Re   = 6371e3;           % [m]   radi terrestre (H-04)
cm.mu   = 3.986004418e14;   % [m^3/s^2]
cm.Rair = 287.05287;        % [J/(kg K)]

%% Requisits del plec
cm.m_pl  = 30;              % [kg]  càrrega útil (MIS-01)
cm.t_ug  = 60;              % [s]   temps de microgravetat (MIS-02)
cm.a_res = 1e-3*cm.g0;      % [m/s^2] nivell de microgravetat (MIS-03)
cm.a_max = 10;              % [g0]  acceleració màxima (MIS-04)

%% Decisions i hipòtesis de P1-P2
cm.h_ug    = 85e3;          % [m]   llindar de microgravetat adoptat (H-13)
cm.marg_h  = 0.10;          % [-]   marge sobre l'alçada de l'arc de microgravetat (H-13)
cm.h_bo    = 35e3;          % [m]   altitud d'apagada (H-08, confirmada a l'escombrat de P2)
cm.pad     = [37.09694 -6.73861];   % El Arenosillo (CEDEA-INTA) [lat lon]
cm.obj     = [36.52 -7.28];         % punt d'impacte objectiu, Golf de Cadis [lat lon]
cm.sig     = [3 3 0.03];            % dispersió 1-sigma: elevació [graus], azimut [graus], v_bo [relatiu] (H-12)
cm.d_seg   = 10;            % [km]  distància mínima de l'impacte a la costa (TRJ-02)
cm.Cd      = 0.4;           % [-]   H-02 (P1-P2)
cm.D       = 0.35;          % [m]   H-02 (P1-P2)
cm.m_fl    = 2*cm.m_pl;     % [kg]  càpsula en vol lliure (H-03)
cm.v_chk   = 450;           % [m/s] cota de |v| a h_ug
cm.m_asc   = 250;           % [kg]  massa efectiva a l'ascens (H-03)
cm.h_chk   = [50 70 85 100]*1e3;
cm.marg_dv = 0.05;          % [-]   marge sobre el Delta v (H-13)

%% Sortides
cm.figures = false;         % true: genera les figures de P1-P2 (perfil, angles, escombrat, mapa)
cm.dir_figures = '';        % carpeta de les figures (buit: resultats/figures_P1_P2)
end
