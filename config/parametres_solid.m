function par = parametres_solid()
% PARAMETRES_SOLID  Dades fixes del motor sòlid (propergol, rendiments, materials) i criteris de disseny.
%
% (Còpia de dimensionat_SRM/parametres_projecte.m.) Les dades que depenen d'altres fases o que són
% decisions de disseny NO són aquí: les posa integracio/dissenya_vehicle.m a partir de config_vehicle.m
% i de fase_P1_P2.m (camps par.p4.*, par.req.Isp1, par.req.mp1, par.tray.elev, par.veh.*).

par.g0    = 9.80665;        % [m/s^2]
par.Ru    = 8.314462618;    % [J/(mol K)]
par.pa_SL = 101325;         % [Pa] pressió ambient a nivell del mar

%% Requisits del motor
par.req.a_max      = 10;      % [g0] acceleració màxima de l'experiment (MIS-04)
par.req.Pc_lim     = 10e6;    % [Pa] pressió de cambra màxima (MOT-01)
par.req.marge_Pc   = 0.15;    % [-]  marge sobre Pc_max per dispersió de Kn i temperatura del gra
                              %      (amb n = 0.62, +5 % de Kn ja dona +14 % de Pc)
par.req.sliver_max = 0.05;    % [-]  fracció de propergol residual admissible
par.req.J_max      = 0.6;     % [-]  relació màxima àrea de gola / àrea inicial del canal
                              %      (canal >= 1.7 vegades la gola; per sobre, combustió erosiva) [cal citar font]

%% Ascens de l'etapa 1 durant el DIMENSIONAMENT del motor (model simple: recta i Cd constant).
% L'elevació la posa dissenya_vehicle.m (la de P1). La verificació completa del vol és a P6_vol/.
par.tray.Cd   = 0.4;          % [-] coeficient d'arrossegament constant (H-02)

%% Propergol ADN/AN/GAP/Al 40/17/25/18 (taula 7.13 = tab:sintesi_propergols, i taula 7.18 = tab:cea_solid_pc)
par.prop.nom       = 'ADN/AN/GAP/Al 40/17/25/18';
par.prop.rho_teo   = 1724;      % [kg/m^3] densitat teòrica (suma de volums, sense porositat)
par.prop.f_rho     = 0.98;      % [-] densitat real / teòrica (porositat ~2 %) [estimació, revisar]
par.prop.a         = 0.97e-3;   % [m/s] coeficient de la llei de Vieille, r = a (p/p0)^n  (ADAN265, GRAIL)
par.prop.p0        = 0.1e6;     % [Pa]  pressió de referència de la llei
par.prop.n         = 0.62;      % [-]   exponent de pressió
par.prop.cstar_CEA = 1621;      % [m/s] CEA, 2.5 MPa, equilibri desplaçat
par.prop.Tc        = 3357;      % [K]
par.prop.M         = 24.2e-3;   % [kg/mol] columna M,(1/n): inclou les fases condensades
par.prop.gamma_c   = 1.138;     % [-] GAMMAs a la cambra (és el valor de la taula 7.13)
par.prop.gamma_t   = 1.142;     % [-] GAMMAs a la gola: governa el cabal crític -> és el que fa servir el codi
% Punt de referència de CEA per ajustar la gamma de la tovera (2.5 MPa, expansió òptima a nivell del mar)
par.prop.CEA_ref   = struct('Pc', 2.5e6, 'eps', 4.61, 'Isp_SL', 241.4, 'CF', 1.460);
% Isp de CEA al buit a 2.5 MPa (taula del annex C) per comprovar el model de tovera
par.prop.CEA_vac   = struct('eps', [4 6 8 10 15 25 40], ...
                            'Isp', [267.8 280.2 288.3 294.1 303.5 313.8 322.0]);
% Escombrat en Pc (taula 7.18): s'usa al mapa de viabilitat
par.prop.taula_Pc     = [2 3 5 7 10]*1e6;
par.prop.taula_IspSL  = [234.1 247.1 262.1 270.9 279.4];   % [s] expansió òptima a nivell del mar
par.prop.taula_cstar  = [1619 1623 1627 1630 1632];        % [m/s]
par.prop.taula_epsopt = [3.81 5.40 7.94 10.18 13.27];

%% Rendiments reals (provisionals: P4 va suposar eta_c* x eta_CF = 0.92)
par.eta.cstar = 0.96;   % combustió incompleta de l'Al, pèrdues de calor [cal citar font]
par.eta.CF    = 0.96;   % divergència, flux bifàsic (34 % d'Al2O3), capa límit [cal citar font]

%% Carcassa, aïllament i tovera (estimació de masses i longituds)
par.carc.material = 'Al 7075-T6';
par.carc.sigma_y  = 503e6;   % [Pa]  límit elàstic [cal citar font]
par.carc.rho      = 2810;    % [kg/m^3]
par.carc.FS       = 1.5;     % [-]   coeficient de seguretat sobre la MEOP
par.carc.t_min    = 2e-3;    % [m]   gruix mínim de fabricació
par.carc.t_aill   = 3e-3;    % [m]   aïllament tèrmic intern (EPDM)
par.carc.rho_aill = 1100;    % [kg/m^3]

par.tov.semiangle_div  = 15;     % [graus] tovera cònica
par.tov.semiangle_conv = 45;     % [graus]
par.tov.t_paret        = 8e-3;   % [m] paret ablativa (carboni-fenòlic)
par.tov.rho_paret      = 1800;   % [kg/m^3]
par.tov.f_unions       = 1.3;    % [-] brides, insert de gola, unions

par.altres.m_ignitor       = 1.5;  % [kg] [estimació]
par.altres.m_estructura_E1 = 15;   % [kg] (antic, ja no s'usa si par.E1 existeix) aletes, interetapa i aviònica
% Resta de l'etapa 1, desglossada (pressupost_vehicle.m la calcula amb D1, D2 i les longituds del vehicle)
par.E1.aletes = struct('N', 4, 'c_arrel', 0.40, 'c_punta', 0.20, 'envergadura', 0.25, ...  % [m] trapezi
                       'gruix', 5e-3, 'rho', 2810, 'f_unions', 1.3);  % Al 7075, placa plana; f_unions: arrel i reblons
par.E1.t_tub     = 2e-3;   % [m] paret de l'interetapa i del con de transició (Al 7075) [suposició]
par.E1.f_anells  = 1.3;    % [-] anells i reforços de l'interetapa i de la transició
par.E1.m_separacio = 1.0;  % [kg] meitat inferior del sistema de separació 1-2 (l'altra meitat és a l'etapa 2)
par.E1.m_avionica  = 1.5;  % [kg] seqüenciador d'encesa i separació, bateria i cablejat [estimació]
par.E1.m_recuperacio = 0;  % [kg] l'etapa 1 no es recupera (decisió pendent)
par.E1.MGA = 0.20;         % [-] marge de creixement de massa sobre tota la massa inert (disseny conceptual)
% Les longituds del vehicle (par.veh.*) les posa dissenya_vehicle.m a partir de config_vehicle.m i del motor líquid.
end
