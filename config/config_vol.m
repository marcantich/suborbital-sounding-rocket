function cf = config_vol()
% CONFIG_VOL  Paràmetres de la simulació de vol (fase P6). Són paràmetres de disseny nous que el
% predimensionament no tenia: guiat, rampa, coast entre etapes, criteri d'apagada de l'etapa 2,
% aerodinàmica per fase, paracaigudes i dispersions del Monte Carlo.

%% Llançament i guiat
cf.guiat      = 'recta';      % 'recta': ascens propulsat en línia recta (H-07, vehicle guiat, com P1-P2)
                              % 'gravity_turn': no guiat; surt de la rampa i l'empenyiment segueix la velocitat
cf.elevacio   = 'P1';         % [graus] 'P1' = l'elevació de l'apuntat (74 graus) | un número
cf.azimut     = 'P1';         % [graus] 'P1' = l'azimut de l'apuntat | un número
cf.ajusta_elevacio = false;   % true: busca l'elevació perquè la càpsula impacti al punt objectiu (abast de P1)
cf.L_rampa    = 10;           % [m] llargada de la rampa (gravity_turn: guiat fins aquí) [suposició]

%% Seqüència de vol
cf.t_sep1     = 0.5;          % [s] retard de la separació de l'etapa 1 després del final de la combustió
cf.t_coast    = 2.0;          % [s] temps entre la separació i l'encesa de l'etapa 2 [suposició]
cf.apagada_E2 = 'esgotament'; % 'esgotament': crema tot el propergol | 'apogeu': tanca vàlvules quan l'apogeu
                              % previst (amb arrossegament) arriba a cf.h_objectiu (precisió de MIS-02)
cf.h_objectiu = 'P1';         % [m] 'P1' = h_apog de la fase P1 (89.73 km) | un número

%% Aerodinàmica (Cd referit a l'àrea frontal de cada configuració)
cf.cd_model = 'mach';         % 'mach': Cd(M) de les taules | 'constant': cf.Cd_const a totes les fases (H-02)
cf.Cd_const = 0.4;
% Corba típica de coet sonda esvelt (subsònic ~0.3, pic transònic, decreixent supersònic) [cal referència]
cf.cd_M      = [0    0.6  0.9  1.0  1.1  1.3  2.0  3.0  5.0  10];
cf.cd_vehicle= [0.30 0.30 0.38 0.50 0.55 0.52 0.42 0.35 0.30 0.28];   % vehicle complet i etapa 2 + càpsula
cf.cd_capsula= [0.35 0.35 0.45 0.60 0.65 0.62 0.52 0.45 0.40 0.38];   % càpsula sola (cos curt, base gran)
cf.Cd_volteig = 0.5;          % [-] etapes gastades que giren: CdA = Cd_volteig * L * D (àrea lateral mitjana)
cf.E1_estable = false;        % true: l'etapa 1 gastada és estable (aletes) i vola de cara: CdA = Cd_E1_estable * A1
cf.Cd_E1_estable = 0.9;       % [-] cos amb el front obert (interetapa) i aletes, referit a l'àrea frontal [suposició]

%% Recuperació de la càpsula (TRJ-03) [suposicions de disseny preliminar]
% Amb la càpsula a la seva velocitat terminal (~230 m/s a 6 km), l'acceleració en obrir un paracaigudes
% és 0.5 rho V^2 CdS / m: per no passar de 10 g0 el pilot ha de ser petit i el principal, rissat (inflat lent).
cf.h_drogue   = 6000;         % [m] obertura del paracaigudes pilot (si a més M < 0.9)
cf.CdS_drogue = 0.30;         % [m^2]
cf.t_infl_drogue = 2.0;       % [s] temps d'inflat (CdS creix linealment)
cf.h_main     = 1500;         % [m] obertura del paracaigudes principal
cf.CdS_main   = 15;           % [m^2] ~8 m/s a nivell del mar amb 60 kg
cf.t_infl_main = 4.0;         % [s] principal rissat

%% Integració
cf.reltol  = 1e-7;
cf.maxstep = 0.05;            % [s] pas màxim durant la propulsió

%% Monte Carlo (montecarlo_vol.m): desviacions 1-sigma [suposicions]
cf.mc.N        = 200;
cf.mc.sig_elev = 1.0;         % [graus]
cf.mc.sig_az   = 1.0;         % [graus]
cf.mc.sig_I1   = 0.02;        % [-] impuls del motor sòlid (dispersió entre motors i temperatura del gra)
cf.mc.sig_I2   = 0.01;        % [-] Isp del motor líquid
cf.mc.sig_Cd   = 0.10;        % [-] coeficient d'arrossegament
cf.mc.sig_m    = 0.02;        % [-] masses inerts
cf.mc.R_obj    = 'P1';        % [km] radi del cercle objectiu de la càpsula, centrat al punt objectiu de P1:
                              % 'P1' = radi que conté el 95 % de la dispersió de P1 (H-12) | un número
end
