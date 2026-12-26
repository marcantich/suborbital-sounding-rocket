function in = entrades_liq()
% ENTRADES_LIQ  Totes les dades d'entrada del motor líquid de l'etapa 2 (HTP98/RP-1).
% Les fan servir prova_liq.m (una sola passada) i tanca_etapa2.m (bucle amb el repartiment de masses).
% Per canviar qualsevol dada, canvieu-la aquí.
%
% LLEGENDA DE L'ORIGEN DE CADA DADA:
%   [INFORME]    surt del vostre informe (taula indicada) o del vostre CEA
%   [TEMA 8]     surt dels apunts del tema 8 (diapositiva indicada)
%   [SUPOSICIÓ]  valor triat per nosaltres: CAL JUSTIFICAR-LO O BUSCAR-NE UNA REFERÈNCIA
%                a l'informe. El comentari diu per què s'ha triat i quin rang és raonable.

%% Encàrrec del motor (pas 1). Provisional: canviarà quan es tanqui el bucle amb el sòlid
in.F   = 5.65e3;     % [N]  empenyiment convergit amb tanca_etapa2.m per a dv2 = 900 m/s (eps_s2 = 0.553,
                     %      m_p2 = 43.4 kg, D2 = 0.35 m): és el motor de l'informe. tanca_etapa2.m el recalcula sol.
                     %      (A la iteració 1 de l'informe, taula 7.15, era 3.12 kN.)
in.tb  = 21.4;       % [s]  [INFORME] temps de combustió de la iteració 1 de P4 (taula 7.15), que es manté
                     %      (hipòtesi de l'informe: no s'optimitza fins a la verificació de la trajectòria).
in.Pc  = 2.5e6;      % [Pa] [INFORME] pressió de cambra, taula 7.9 (triada a §7.3.1)
in.OF  = 7.04;       % [-]  [INFORME] relació de mescla d'Isp màxima, CEA, taula 7.12
in.Isp = 284;        % [s]  [INFORME] taula 7.14: 0.92 x 308.2 s (CEA al buit, eps = 15).
                     %      El 0.92 és un rendiment global que l'informe ja marca com a provisional.

%% Tovera (pas 3)
in.cstar_CEA = 1648;   % [m/s] [INFORME] CEA, taula 7.13
in.eta_cstar = 0.95;   % [-]   [SUPOSICIÓ] rendiment de la cambra (c* real / c* teòrica).
                       %       Triat perquè 0.95 x 0.968 (tovera) = 0.92, el global que va fer servir
                       %       l'informe. Rang típic en motors petits: 0.92-0.98. L'informe diu
                       %       "[Pendent: rendiments del motor líquid]": cal una referència (p. ex. Sutton).
in.eps       = 15;     % [-]   [INFORME] relació d'àrees de l'OWA (taula 7.12). PROVISIONAL: la tria
                       %       definitiva es fa a l'estudi de toveres (requisit MOT-02), perquè depèn de
                       %       l'altitud on s'encén l'etapa 2.
in.gamma     = 1.125;  % [-]   [INFORME] CEA, taula 7.13. Es fa servir constant al llarg de la tovera
                       %       (hipòtesi de model: només per estimar Pe; el valor exacte el dona CEA).

%% Cambra (pas 4)
in.Lstar      = 1.65;  % [m]    [TEMA 8] diap. 20: H2O2/RP-1 amb llit catalític, 1.52-1.78 m.
                       %        [SUPOSICIÓ] prenem el valor del mig del rang.
in.theta_conv = 20;    % [graus] [SUPOSICIÓ] semiangle del convergent. És el valor de l'exemple del
                       %        tema 8 (diap. 23); el rang habitual és 20-45 graus. Afecta poc:
                       %        amb 30 graus, Dc passa de 95 a 100 mm i el convergent s'escurça.

%% Pressions (pas 5)
in.dp_inj_frac = 0.20;   % [-]  [TEMA 8] diap. 9: caiguda de pressió als injectors, 15-20 % de Pc.
                         %      [SUPOSICIÓ] prenem el 20 % (extrem alt): com més caiguda, més aïllada
                         %      queda la cambra de les oscil·lacions de pressió de l'alimentació.
in.dp_cat      = 1.29e6; % [Pa] caiguda de pressió al llit catalític de l'HTP (només oxidant).
                         %      Font: Božić et al., "Peroxide catalyst chamber with flow capacity of 1 kg/s",
                         %      Space Propulsion 2014 (DLR). Llit de malles d'argent, D = 100 mm, L = 0.13 m.
                         %      Assajos a ~1 kg/s (els 3, 4 i 5: 1.037, 1.01 i 0.994 kg/s): caiguda de 12.9,
                         %      13.16 i 12.64 bar -> mitjana 12.9 bar. El nostre cabal d'HTP és 1.78 kg/s: el llit
                         %      s'escala amb la mateixa càrrega G (in.cat.G), i per tant amb la mateixa caiguda.
                         %      (Abans hi havia 0.4 MPa sense referència: era massa optimista.)
                         %      Nota: el DLR va assajar HTP del 87.5 %; amb 98 % la descomposició és més calenta.
in.dp_lin_ox   = 0.3e6;  % [Pa] [SUPOSICIÓ] línies i vàlvules de l'HTP. Ordre de magnitud de l'exemple
                         %      del tema 8 (diap. 47: 3 bar al circuit d'oxidant).
in.dp_lin_f    = 0.3e6;  % [Pa] [SUPOSICIÓ] línies i vàlvules del RP-1, igual que l'oxidant.
                         %      [HIPÒTESI] sense refrigeració regenerativa (cambra ablativa): si el RP-1
                         %      refrigerés la cambra, caldria sumar-hi la caiguda del circuit de refrigeració.

%% Dipòsits (pas 6)
in.rho_ox   = 1430;   % [kg/m^3] densitat de l'HTP98 a 20 graus C: 1.43 g/cm3.
                      %      Font: taula de densitats de solucions de H2O2 (98 % -> 1.43 g/cm3 a 20 C),
                      %      Wikipedia "Hydrogen peroxide"; coherent amb 1.450 g/cm3 del H2O2 pur (Evonik).
in.rho_f    = 810;    % [kg/m^3] [SUPOSICIÓ] densitat del RP-1. Valor habitual: CAL CITAR-NE LA FONT.
in.eps_E    = 0.98;   % [-]  [TEMA 8] eficiència d'expulsió, valor de l'exercici de la diap. 32
in.vol_mort = 0.05;   % [-]  [TEMA 8] volum mort per dilatació tèrmica, valor de l'exercici de la diap. 32
in.D_ox     = 0.250;  % [m]  [SUPOSICIÓ] diàmetre exterior del dipòsit d'HTP. Al diàmetre del coet (0.35 m)
                      %      el dipòsit seria gairebé només els dos fons i més pesat; a 250 mm queda un
                      %      cilindre de veritat (~0.77 m de llarg). Es pot moure entre 200 i 300 mm.
in.D_f      = 0.200;  % [m]  [SUPOSICIÓ] diàmetre exterior del dipòsit de RP-1. A 300 mm o més no hi cap
                      %      (els dos fons ja fan més volum que el que cal).
% MARGES DE SEGURETAT DELS DIPÒSITS. N'hi ha dos, i actuen en llocs diferents:
in.eta_sigma = 0.9;   % [-]  [TEMA 8] factor de correcció sobre el LÍMIT ELÀSTIC (exercici de la diap. 32):
                      %      "marge de seguretat per defectes de producció tant de la composició dels aliatges
                      %      com de la construcció dels dipòsits". El material es dimensiona amb 0.9 x sigma_y.
                      %      És el "0.9 sigma" que surt a les fórmules de les diapositives 25-31.
in.FS_dip    = 1.0;   % [-]  Factor sobre la PRESSIÓ: pressió de càlcul = FS_dip x pressió de treball.
                      %      FS_dip = 1 vol dir dimensionar amb la pressió de treball (4.59 MPa), que és el que
                      %      fa l'exercici de la diap. 32 (10 bar de treball, sense cap factor sobre la pressió).
                      %      El marge del tema és el eta_sigma i el factor de soldadura z.
                      %      [SUPOSICIÓ] Si es volgués un marge addicional (p. ex. FS_dip = 1.5, com la carcassa
                      %      del sòlid a parametres_projecte.m), els dipòsits pesarien un 65 % més
                      %      (de 17.5 a 28.9 kg; m_s2 de 53.8 a 68.4 kg, abans de tornar a tancar el bucle).
                      %      LIMITACIÓ (per a l'informe): és un dimensionament preliminar amb el mètode del curs
                      %      (EN 13445 simplificada). Les fórmules del tema (0.9 sigma) són menys conservadores
                      %      que la norma completa, i la norma per a material de vol és l'ECSS-E-ST-32-02
                      %      (Structural design and verification of pressurized hardware), amb factors de
                      %      seguretat propis i la pressió màxima del sistema (no la nominal). La verificació
                      %      amb aquesta norma és enginyeria de detall, fora de l'abast del plec.

% Material del dipòsit d'HTP98: ALUMINI 5254-O
% Criteri: el material ha de ser de Classe 1 amb l'HTP98 (ús il·limitat). Classes de compatibilitat
% (AFRPL-TR-67-144, Hydrogen Peroxide Handbook, 1967, recollit a la Peroxide Web Page de la USU, cap. 7):
%   Classe 1 = ús il·limitat | Classe 2 = contactes curts repetits (màx. 1 setmana a 70 F)
%   Classe 3 = només contacte curt, un sol ús | Classe 4 = no recomanat
% Aluminis segons AFRPL-TR-67-144:  1060, 5254, 5652, 7072 -> Classe 1 ;  6061 -> Classe 2 ;
%   2024 -> Classe 3/4 ;  7075, 2014, 2017 -> Classe 4.  Inox 304, 316, 347 -> Classe 2.
% Solvay (fitxa "Materials of Construction for the Storage of H2O2"): l'alumini d'alta puresa és el
% material més compatible; els aliatges 1060 i 5254 en són els exemples.
% Dels Classe 1, el 5254 és el més resistent (l'1060 és gairebé alumini pur, molt tou; el 7072 només
% es fa servir com a recobriment). L'Al 7039 de la diap. 32 (sèrie 7xxx, amb zinc) no surt a la llista
% i la seva família (7075) és de Classe 4: es descarta per a l'HTP.
% Es dimensiona amb l'estat RECUIT (O): la soldadura recou la zona soldada dels estats endurits (H).
in.mat_ox.nom     = 'Al 5254-O';
in.mat_ox.sigma_y = 100e6;   % [Pa]     límit elàstic de 5254-O. Font: MakeItFrom, "5254-O Aluminum"
                             %          (rang de tots els estats del 5254: 100-270 MPa).
in.mat_ox.rho     = 2660;    % [kg/m^3] densitat. Font: AA Standards / ASTM B209 (2.66 g/cm3).
in.mat_ox.z       = 0.7;     % [-]      [TEMA 8] factor de soldadura (diap. 25-28)
% [HIPÒTESI] El dipòsit es passiva abans d'omplir-lo (la USU indica que la majoria de metalls s'han de
% passivar abans de fer-los servir amb HTP).

% Material del dipòsit de RP-1: ALUMINI 7039-T64 (el de l'exercici de la diap. 32)
% El RP-1 no té problemes de compatibilitat, i es manté el criteri de l'exercici (mínima massa i cost):
%   rho/sigma: Ti 5.6 | Al 7039 7.2 | Super Duplex 14.2 ;  (rho/sigma) x EUR/t: Ti 83 000 | Al 15 600 | SD 14 900
% L'alumini costa el mateix que el Super Duplex i pesa la meitat; el titani costa més de 5 vegades més.
in.mat_f.nom     = 'Al 7039-T64';
in.mat_f.sigma_y = 380e6;    % [Pa]     [TEMA 8] diap. 32
in.mat_f.rho     = 2740;     % [kg/m^3] [TEMA 8] diap. 32
in.mat_f.z       = 0.7;      % [-]      [TEMA 8] factor de soldadura
% beta (criteri e_y dels fons) el calcula el programa amb la corba r/Di = 0.1 del gràfic de la diap. 30.
% MATERIALS DEL CIRCUIT D'HTP (fora dels dipòsits). S'usaran al pas 8 (massa de l'etapa).
% [HIPÒTESI] Tot el que toca HTP és de Classe 1 fins a les vàlvules principals; a partir de les vàlvules,
% inox (Classe 2), perquè són peces calentes o comercials:
%  - Línies del dipòsit fins a les vàlvules principals: Al 5254 (Classe 1, mateix material que el dipòsit).
%    Fan contacte permanent amb l'HTP des que es carrega el coet, com el dipòsit.
%  - Vàlvules, llit catalític, injector i línies posteriors: inox 304L passivat (Classe 2, AFRPL-TR-67-144).
%    Motius: (1) el llit catalític i l'injector estan a temperatura de descomposició de l'HTP, i el 5254
%    només es pot fer servir fins a ~190 C (MakeItFrom, temperatura màxima mecànica);
%    (2) les vàlvules es compren fetes, i per a HTP es fabriquen en inox passivat;
%    (3) l'HTP només els toca durant el vol (vàlvules tancades fins a l'encesa): n'hi ha prou amb Classe 2.
in.mat_lin_ox = in.mat_ox;           % línies d'HTP fins a les vàlvules: Al 5254-O
in.mat_valv.nom     = 'Inox 304L';   % vàlvules, llit catalític, injector
in.mat_valv.sigma_y = 170e6;         % [Pa]     304L recuit, valor mínim. CAL CITAR LA FITXA (p. ex. EN 10088 / 1.4307)
in.mat_valv.rho     = 7900;          % [kg/m^3] CAL CITAR LA FITXA
in.mat_valv.z       = 0.7;           % [-]      [TEMA 8] factor de soldadura (s'usa a la carcassa de la cambra)
% Línies de RP-1: sense problema de compatibilitat; mateix material que el seu dipòsit.
in.mat_lin_f  = in.mat_f;

in.e_min = 1.5e-3;    % [m]  [SUPOSICIÓ] gruix mínim de fabricació (aquí no s'arriba a aplicar).

%% Gas pressuritzant (pas 7)
in.gas.nom   = 'Heli';
in.gas.R     = 2077;   % [J/(kg K)] constant de l'heli (8.314/0.004003)
in.gas.gamma = 1.66;   % [-]  gas monoatòmic
% [SUPOSICIÓ] Heli i no nitrogen o aire (l'exemple de la diap. 47-48 fa servir aire). Calculat amb aquest
% mateix codi (canviant R i gamma), per als 35.7 L de dipòsits a 4.59 MPa i ampolla de Ti a 30 MPa:
%     Heli     (R = 2077, gamma = 1.66): gas 0.54 kg + ampolla 4.54 kg (10.9 L) = 5.08 kg
%     Nitrogen (R = 296.8, gamma = 1.40): gas 3.18 kg + ampolla 3.83 kg (9.2 L) = 7.01 kg
% El nitrogen necessita una ampolla una mica més petita (gamma més baixa), però el gas pesa unes sis
% vegades més: l'heli estalvia ~1.9 kg. Tots dos són inerts amb l'HTP. Per canviar a nitrogen:
%     in.gas.nom = 'Nitrogen'; in.gas.R = 296.8; in.gas.gamma = 1.40;
in.T0     = 293;       % [K]  [SUPOSICIÓ] temperatura inicial del gas (ambient, 20 C)
in.p_amp0 = 30e6;      % [Pa] [SUPOSICIÓ] pressió inicial de l'ampolla: valor habitual d'ampolles d'alta
                       %      pressió (300 bar), dins de l'entrada màxima del regulador (310 bar). CAL REFERÈNCIA.
in.dp_reg = 0.5e6;     % [Pa] [SUPOSICIÓ] caiguda mínima del regulador: l'ampolla ha d'acabar com a mínim
                       %      0.5 MPa per sobre dels dipòsits perquè el regulador funcioni. CAL REFERÈNCIA.
in.N_amp  = 1;         % [-]  nombre d'ampolles del rack. [HIPÒTESI] Un sol rack i un sol regulador
                       %      alimenten els dos dipòsits (pressió regulada, diap. 38; decidit al pas 5).
                       %      La massa total gairebé no depèn de N (en paret prima, massa proporcional a
                       %      P*V); N només canvia com s'encaixen dins del coet.
% Material de les ampolles: TIMETAL 6-4 ELI (Ti-6Al-4V ELI, Grau 23), de la taula de la diap. 32.
% Criteri de l'exercici (massa i cost). A 30 MPa mana la massa, i el titani té la rho/sigma més baixa de
% la taula (Ti 5.6 | Al 7039 7.2 | Super Duplex 14.2). Calculat amb aquest codi: ampolla de Ti 4.54 kg,
% d'Al 7039-T64 6.19 kg. En una peça de pocs kg, el preu del titani pesa poc en el cost total.
% [SUPOSICIÓ] El titani és inert amb l'heli. El Ti és de Classe 4 amb l'HTP (AFRPL-TR-67-144), però
% l'ampolla només conté heli: l'heli arriba als dipòsits a través del regulador i el Ti no toca l'HTP.
% NOTA: amb FS_dip = 1, l'ampolla també es dimensiona amb la pressió de treball (30 MPa). Els marges són
% eta_sigma = 0.9 i z = 0.7, que junts equivalen a treballar al 63 % del límit elàstic.
in.mat_amp.nom     = 'Ti-6Al-4V ELI';
in.mat_amp.sigma_y = 795e6;  % [Pa]     [TEMA 8] diap. 32
in.mat_amp.rho     = 4420;   % [kg/m^3] [TEMA 8] diap. 32
in.mat_amp.z       = 0.7;    % [-]      [TEMA 8] factor de soldadura (diap. 25)

%% Massa de l'etapa (pas 8)
% --- Cambra i tovera: mateix model que la tovera del sòlid (parametres_projecte.m, par.tov)
in.tov.semiangle_div = 15;     % [graus] [INFORME] tovera cònica de 15 graus, com el sòlid (par.tov.semiangle_div)
in.tov.t_abl     = 8e-3;       % [m]     [INFORME] paret ablativa de carboni-fenòlic, com el sòlid (par.tov.t_paret)
in.tov.rho_abl   = 1800;       % [kg/m^3] [INFORME] com el sòlid (par.tov.rho_paret)
in.tov.f_unions  = 1.3;        % [-]     [INFORME] brides i unions, com el sòlid (par.tov.f_unions)
in.tov.e_min_carc = 1.5e-3;    % [m]     [SUPOSICIÓ] gruix mínim de la carcassa d'inox de la cambra
                               %  [HIPÒTESI] Cambra ablativa (pas 5: sense refrigeració regenerativa). Per a 21 s
                               %  de combustió és una solució habitual; CAL REFERÈNCIA.
% --- Línies
in.v_linia   = 5;              % [m/s]   [SUPOSICIÓ] velocitat del líquid a les línies. CAL REFERÈNCIA
                               %         (valor baix per limitar les pèrdues de pressió del pas 5).
in.L_lin_ox  = 1.0;            % [m]     [SUPOSICIÓ] llargada de la línia d'HTP (dipòsit -> motor)
in.L_lin_f   = 1.0;            % [m]     [SUPOSICIÓ] llargada de la línia de RP-1
in.e_min_tub = 1.0e-3;         % [m]     [SUPOSICIÓ] gruix mínim de tub
% --- Tub estructural de l'etapa 2
in.pell.D   = 0.35;            % [m]     diàmetre de l'etapa 2 i de la càpsula (H-02). L'etapa 1 és de 0.45 m
                               %         (cfg.D de main_dimensionat_srm.m); una transició cònica uneix els dos trams.
                               %         Comparativa 0.45 / 0.40 / 0.35 m: amb 0.35 m la massa a l'enlairament baixa
                               %         ~18 kg i, sobretot, l'arrossegament després de la separació baixa un 40 %.
                               %         Límit: l'ampolla d'heli (~290 mm amb la paret) ha de cabre a dins.
in.pell.t   = 1.5e-3;          % [m]     [SUPOSICIÓ] gruix de la pell. CAL JUSTIFICAR (càrregues fora d'abast)
in.pell.mat = in.mat_f;        % [-]     Al 7039-T64, el de la diap. 32 (no toca l'HTP)
in.L_folg   = 0.05;            % [m]     [SUPOSICIÓ] folgança entre elements (suports, línies, vàlvules)
in.n_folg   = 4;               % [-]     dipòsit HTP | dipòsit RP-1 | ampolla | motor | aviònica
in.L_avionica = 0.20;          % [m]     [SUPOSICIÓ] llargada reservada per a l'aviònica de l'etapa 2
% --- LLIT CATALÍTIC (es calcula a escala del llit del DLR, mateixa font que in.dp_cat)
in.cat.G      = 127;      % [kg/(s m^2)] càrrega del llit (cabal per unitat d'àrea) dels assajos del DLR a ~1 kg/s:
                          %   1.0 kg/s / (pi/4 x 0.100^2 m^2) = 127. Mateixa càrrega -> mateixa caiguda de pressió.
in.cat.L      = 0.13;     % [m]  llargada efectiva del llit (DLR)
in.cat.n_mall = 172;      % [-]  nombre de malles d'argent (DLR, assajos)
in.cat.mesh   = 20;       % [fils/polzada] [SUPOSICIÓ] malla 20x20, la habitual en llits d'HTP (p. ex. el
                          %   propulsor de 4.2 g/s amb malla d'argent 20x20 del Journal of Engineering Science
                          %   and Military Technologies). El DLR no dona la malla.
in.cat.d_fil  = 0.34e-3;  % [m]  [SUPOSICIÓ] diàmetre de fil d'una malla 20x20 habitual (0.0135 polzades). CAL REFERÈNCIA.
in.cat.rho_Ag = 10490;    % [kg/m^3] densitat de l'argent
in.cat.mat.nom = 'Inconel 718';   % carcassa del llit: Inconel 718, com el DLR ("rated for HTP up to 98 wt%")
in.cat.mat.sigma_y = 1030e6;      % [Pa] [SUPOSICIÓ] límit elàstic de l'Inconel 718 envellit. CAL CITAR LA FITXA.
in.cat.mat.rho     = 8190;        % [kg/m^3] CAL CITAR LA FITXA
in.cat.mat.z       = 0.7;         % [-] [TEMA 8]
in.cat.e_min  = 2e-3;     % [m]  [SUPOSICIÓ] gruix mínim de la carcassa (mana sobre el de pressió)
in.cat.L_extra = 0.05;    % [m]  [SUPOSICIÓ] suport, retenidor i col·lector d'entrada (el DLR els descriu però no en dona mides)
% [HIPÒTESI] Amb HTP del 98 % la temperatura de descomposició s'acosta a la de fusió de l'argent: a la pràctica
% el llit porta també malles de níquel/monel o catalitzador ceràmic. Limitació a mencionar a l'informe.

% --- INJECTOR (cap d'injecció del RP-1 dins del gas descompost). Sense referència de massa: es calcula
%     com un disc d'inox del diàmetre de la cambra i un factor per als col·lectors.
in.inj.t      = 10e-3;    % [m]  [SUPOSICIÓ] gruix de la placa d'injecció
in.inj.f_col  = 1.3;      % [-]  [SUPOSICIÓ] col·lectors i unions (el mateix factor que a la tovera)

% --- ORIFICIS DELS INJECTORS (pas 9). Tipus d'orifici: tub curt amb entrada arrodonida, L/D > 3
%     (tema 8, diap. 12), el de C_D més alt de la taula: menys àrea per al mateix cabal.
in.inj.d_ox    = 1.57e-3;  % [m]  [TEMA 8] diàmetre de partida dels orificis d'HTP: valor de la taula de la diap. 12
in.inj.Cd_ox   = 0.90;     % [-]  [TEMA 8] diap. 12: tub curt amb entrada arrodonida, d = 1.57 mm -> C_D = 0.90
in.inj.d_f     = 1.00e-3;  % [m]  [TEMA 8] diàmetre de partida dels orificis de RP-1: valor de la taula de la diap. 12
in.inj.Cd_f    = 0.88;     % [-]  [TEMA 8] diap. 12: tub curt amb entrada arrodonida, d = 1.00 mm -> C_D = 0.88
                           %      (el programa ajusta el diàmetre exacte un cop fixat el nombre d'orificis)
in.inj.gamma_f = 30;       % [graus] [SUPOSICIÓ] semiangle de cada doll de RP-1 respecte de l'eix (dolls que
                           %      xoquen de dos en dos). CAL REFERÈNCIA (valors habituals 15-45 graus).

% --- VÀLVULES (catàlegs de components de vol). Massa unitària x nombre.
%  Principals (HTP i RP-1): Valcor V27700-185-W, vàlvula de solenoide de vol compatible amb H2O2, 935 psi
%  (6.4 MPa), cos de 316/titani, 1.54 kg (satnow.com, fitxa del producte). Pressió de treball > 4.6 MPa: OK.
in.valv.m_principal = 1.54;  in.valv.n_principal = 2;
%  Ompliment i buidatge (HTP, RP-1 i heli): space-propulsion.com, "Fill & Drain Valves": massa < 0.09 kg.
in.valv.m_omplir    = 0.09;  in.valv.n_omplir    = 3;
%  Vàlvules petites (aïllament de l'heli, venteig, alleujament): mateix catàleg, < 0.16 kg segons el tipus.
in.valv.m_petita    = 0.16;  in.valv.n_petita    = 3;

% --- REGULADOR D'HELI: Emerson TESCOM 44-1300 (cos d'inox 316, vàlvula principal de 3/8").
%  Requisits: entrada fins a 300 bar (ampolla), sortida regulada = pressió dels dipòsits (~4.6 MPa, el
%  programa la imprimeix), cabal mitjà d'heli ~22 g/s (el programa l'imprimeix) amb només 0.5 MPa de salt
%  al final de la combustió.
%  Fitxa del fabricant (discreteautomation.emerson.com/product/tescom-44-1300):
%    entrada màxima 4500 psig / 310 bar (6000 psig / 414 bar disponible); sortida 0-1000 psig / 0-69 bar
%    (també 0-1500 i 0-2500 psig); Cv = 0.8 (vàlvula de 1/4") o 2.0 (3/8"); massa sense manòmetres 2.8 kg;
%    temperatura de funcionament -26 a 104 C.
%  Comprovació del cabal (fórmula de Cv per a gas, règim subcrític, el cas pitjor: ampolla a 5.1 MPa al final
%  i sortida a 4.6 MPa, heli a 20 C, Q = 1360 Cv sqrt(dp P2/(G T)) en scfh, psi i R): amb Cv = 2.0 passen
%  ~90 g/s d'heli; amb Cv = 0.8, ~37 g/s. Es tria Cv = 2.0 per marge (el gas fred encara en fa passar més).
%  Abans es feia servir l'Air Liquide GPR-M (5 kg, Ariane 5), però la seva sortida és de 31.4 bar: no arriba
%  a la pressió dels dipòsits. Els reguladors de vol qualificats (VACCO, Stanford Mu) tenen sortides de 15-22 bar.
%  [LIMITACIÓ] El TESCOM 44-1300 és un regulador industrial (immersió i trailers de gas), no qualificat per a
%  vol; la qualificació (vibracions, temperatura) és enginyeria de detall. El gas surt de l'ampolla molt fred
%  (expansió adiabàtica, pas 7): cal escalfar-lo o comprovar-ne la temperatura mínima (-26 C).
in.m_regulador = 2.8;     % [kg]

% --- AVIÒNICA DE L'ETAPA 2: control de les vàlvules, sensors de pressió, bateria i cablejat.
%  [SUPOSICIÓ] Sense referència directa. El sistema de servei complet del vehicle (telemetria, etc.) va a la
%  càpsula (m_fl = 60 kg, H-03). Com a ordre de magnitud: el mòdul de servei del REXUS 2 porta 13.0 kg
%  d'equips per a TOT el coet (alimentació, MIDAS, telemetria, transponedor) (REXUS 2, core.ac.uk).
in.m_avionica = 2.0;      % [kg]

% --- SEPARACIÓ DE LA CÀPSULA: Rocket Lab / PSC Advanced Lightband, 8-24 polzades de diàmetre de
%  cargols, massa total 2.03-4.98 kg (satnow.com). Interpolat al nostre diàmetre (0.35 m = 13.8 polzades):
%  3.1 kg en total; [HIPÒTESI] la meitat (un anell) es queda a l'etapa 2 i l'altra meitat va amb la càpsula.
in.sep.D_in = [8 24];  in.sep.m = [2.03 4.98];  in.sep.f_E2 = 0.5;

% --- Valors de la fase P4 (taula 7.15), només per comparar
in.ms2_P4  = 24.0;             % [kg]
in.eps2_P4 = 0.50;             % [-]
in.mE2_P4  = 48.0;             % [kg]  etapa 2 plena (24 kg de propergol + 24 kg d'estructura)
end
