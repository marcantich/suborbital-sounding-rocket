function liq = dimensiona_liq(in)
% DIMENSIONA_LIQ  Dimensionament del motor líquid pressure-fed de l'etapa 2 (HTP98/RP-1).
%
% Es construeix pas a pas seguint el tema 8 (Propergols líquids). Cada secció indica
% d'on surt cada fórmula i cada dada.
%
%   in  : struct amb l'encàrrec del motor (vegeu prova_liq.m)
%   liq : struct amb els resultats
%
% Passos fets fins ara:
%   1. Encàrrec del motor (entrades)
%   2. Cabals
%   3. Gola i sortida de la tovera
%   4. Cambra de combustió
%   5. Pressions
%   6. Dipòsits
%   7. Gas pressuritzant
%   8. Massa de l'etapa 2
%   9. Injectors
%
% TOTS ELS VALORS SUPOSATS són entrades i estan a prova_liq.m, marcats amb [SUPOSICIÓ].
% En aquest fitxer només hi ha fórmules; les HIPÒTESIS DE MODEL es marquen amb [HIPÒTESI].
%   [HIPÒTESI] Empenyiment i cabal constants durant tota la combustió (pressió regulada).
%   [HIPÒTESI] F i Isp són valors al buit (l'etapa 2 opera gairebé al buit; es revisa a la trajectòria).

g0 = 9.80665;   % [m/s^2] gravetat estàndard (constant física)

%% 1. ENCÀRREC DEL MOTOR (entrades)
% Surten de la taula 7.15 de l'informe (fase P4) i de la taula 7.13 (CEA).
F   = in.F;     % [N]   empenyiment
tb  = in.tb;    % [s]   temps de combustió
Pc  = in.Pc;    % [Pa]  pressió de cambra
OF  = in.OF;    % [-]   relació de mescla oxidant/combustible (en massa)
Isp = in.Isp;   % [s]   impuls específic real (CEA x rendiment)

%% 2. CABALS
% Definició d'impuls específic: F = mdot * Isp * g0
mdot    = F/(Isp*g0);          % [kg/s] cabal total
mdot_ox = mdot*OF/(1 + OF);    % [kg/s] cabal d'oxidant (HTP98)
mdot_f  = mdot/(1 + OF);       % [kg/s] cabal de combustible (RP-1)

% Massa de propergol que es crema durant tb
mp    = mdot*tb;               % [kg] total
mp_ox = mdot_ox*tb;            % [kg] HTP98
mp_f  = mdot_f*tb;             % [kg] RP-1

liq.mdot = mdot;  liq.mdot_ox = mdot_ox;  liq.mdot_f = mdot_f;
liq.mp   = mp;    liq.mp_ox   = mp_ox;    liq.mp_f   = mp_f;

%% 3. GOLA I SORTIDA DE LA TOVERA
% Velocitat característica real: la de CEA per un rendiment de combustió.
% Isp = 0.92 x Isp_CEA es reparteix en eta_c* = 0.95 (cambra) i eta_CF = 0.92/0.95 = 0.968 (tovera).
cstar = in.eta_cstar*in.cstar_CEA;     % [m/s]

% Definició de c* (tema 3 i tema 8): c* = Pc*At/mdot  ->  At = mdot*c*/Pc
At = mdot*cstar/Pc;                    % [m^2] àrea de la gola
Dt = sqrt(4*At/pi);                    % [m]   diàmetre de la gola

% Coeficient d'empenyiment: F = CF*Pc*At (equivalent a CF = Isp*g0/c*)
CF = F/(Pc*At);                        % [-]

% Sortida de la tovera: relació d'àrees eps = Ae/At
Ae = in.eps*At;                        % [m^2]
De = sqrt(4*Ae/pi);                    % [m]

% Pressió de sortida: Mach de sortida a partir d'eps i relació isentròpica de pressions.
% [HIPÒTESI] Flux isentròpic amb gamma constant (aproximació; CEA dona Pe exacta amb equilibri desplaçat).
gam  = in.gamma;
epsM = @(M) 1./M.*((2/(gam+1))*(1 + (gam-1)/2*M.^2)).^((gam+1)/(2*(gam-1)));
Me   = fzero(@(M) epsM(M) - in.eps, [1.01 10]);
Pe   = Pc/(1 + (gam-1)/2*Me^2)^(gam/(gam-1));    % [Pa]

liq.cstar = cstar;  liq.At = At;  liq.Dt = Dt;  liq.CF = CF;
liq.Ae = Ae;  liq.De = De;  liq.Me = Me;  liq.Pe = Pe;

%% 4. CAMBRA DE COMBUSTIÓ (tema 8, diapositives 19-22)
% Longitud característica L* = Vc/At: valor experimental tabulat (diap. 20).
% H2O2/RP-1 (incloent-hi el llit catalític): L* = 152-178 cm.
Vc = in.Lstar*At;                                  % [m^3] volum de la cambra

% Longitud del tram cilíndric, fórmula empírica en funció del diàmetre de gola (diap. 22, en cm)
dg_cm = Dt*100;
Lc = exp(0.029*log(dg_cm)^2 + 0.47*log(dg_cm) + 1.94)/100;   % [m]

% [HIPÒTESI] Cambra cilíndrica + convergent troncocònic (geometria del tema 8, diap. 21-22).
% Diàmetre de la cambra amb el convergent de semiangle theta, iteratiu (diap. 22):
%   Vc = pi/24*(6*Lc*Dc^2 + (Dc^3 - Dt^3)/tan(theta))
%   Dc = sqrt( (Dt^3 + 24/pi*Vc*tan(theta)) / (Dc + 6*Lc*tan(theta)) )
th = deg2rad(in.theta_conv);
Dc = 2*Dt;                                         % valor inicial de la iteració (no afecta el resultat)
for k = 1:200
    Dc_nou = sqrt((Dt^3 + 24/pi*Vc*tan(th))/(Dc + 6*Lc*tan(th)));
    if abs(Dc_nou - Dc) < 1e-9, break, end
    Dc = Dc_nou;
end
eps_c  = (Dc/Dt)^2;                                % [-] relació de contracció Ac/At (diap. 21)
L_conv = (Dc - Dt)/2/tan(th);                      % [m] longitud del convergent

liq.Vc = Vc;  liq.Lc = Lc;  liq.Dc = Dc;  liq.eps_c = eps_c;  liq.L_conv = L_conv;

%% 5. PRESSIONS: de la cambra cap enrere fins als dipòsits
% El líquid ha d'arribar a la cambra amb Pc més totes les pèrdues de pressió del camí:
%   p_dipòsit = Pc + dp_injectors + dp_llit_catalític (només HTP) + dp_línies_i_vàlvules
dp_inj  = in.dp_inj_frac*Pc;                       % [Pa] injectors (tema 8, diap. 9: 15-20 % de Pc)
p_ox    = Pc + dp_inj + in.dp_cat + in.dp_lin_ox;  % [Pa] pressió necessària al dipòsit d'HTP98
p_f     = Pc + dp_inj + in.dp_lin_f;               % [Pa] pressió necessària al dipòsit de RP-1

% [HIPÒTESI] Un sol regulador d'heli pressuritza els dos dipòsits a la mateixa pressió (la més alta).
% L'excés del costat del RP-1 es perd en una vàlvula o un orifici calibrat a la línia.
p_dip = max(p_ox, p_f);                            % [Pa] pressió de treball dels dipòsits (MEOP)

liq.dp_inj = dp_inj;  liq.p_ox = p_ox;  liq.p_f = p_f;  liq.p_dip = p_dip;

%% 6. DIPÒSITS (tema 8, diap. 24-31)
% [HIPÒTESI] Dipòsits cilíndrics amb fons Klöpper (DIN 28011), perquè l'etapa opera dins
% l'atmosfera (diap. 33: dins l'atmosfera -> esbeltesa -> cilíndrics).
% Volum (diap. 24): massa carregada = massa cremada / eficiència d'expulsió, i volum mort a sobre.
P_calc = in.FS_dip*p_dip;                          % [Pa] pressió de càlcul (FS_dip = 1: la de treball)
dox = diposit_klopper(mp_ox/in.eps_E, in.rho_ox, in.vol_mort, in.D_ox, P_calc, in.mat_ox, in.e_min, in.eta_sigma);
df  = diposit_klopper(mp_f /in.eps_E, in.rho_f,  in.vol_mort, in.D_f,  P_calc, in.mat_f,  in.e_min, in.eta_sigma);
m_dip = dox.m + df.m;                              % [kg] massa dels dos dipòsits buits
V_dip = dox.V + df.V;                              % [m^3] volum interior total (per a l'heli, pas 7)

liq.P_calc = P_calc;  liq.dip_ox = dox;  liq.dip_f = df;  liq.m_dip = m_dip;  liq.V_dip = V_dip;

%% 7. GAS PRESSURITZANT (tema 8, diap. 37-39 i 47-48)
% [HIPÒTESI] Pressió regulada (diap. 38): un sol conjunt d'ampolles i un sol regulador alimenten els dos
% dipòsits a la pressió de treball p_dip durant tota la combustió.
% DECISIÓ: es descarta l'alimentació per purga (blow-down, diap. 38). Tot i que estalviaria el regulador
% (~5 kg), la pressió de cambra i l'empenyiment baixarien durant la combustió, i tot el dimensionament
% (cabals, gola, ascens de la fase P2) suposa empenyiment constant. La pressió regulada és, a més, el
% sistema treballat a l'assignatura (exemple de les diap. 47-48).
% Al final de la combustió el gas ha d'omplir TOT el volum dels dipòsits (V_dip) a p_dip.
% A l'ampolla el gas s'expandeix ràpidament: [HIPÒTESI] expansió adiabàtica a l'ampolla (diap. 48):
%   m0 = (Pp*Vp/(R*T0)) * gamma/(1 - pg/p0)
%   Pp = pressió dels dipòsits, Vp = volum dels dipòsits, p0 = pressió inicial de l'ampolla,
%   pg = pressió final de l'ampolla (no pot baixar de p_dip + la caiguda mínima del regulador).
% Significat dels dos factors:
%   gamma          -> el gas es refreda en expandir-se ràpidament dins l'ampolla (adiabàtic). Un gas
%                     fred empeny menys, així que cal més massa que si l'expansió fos isoterma
%                     (en isoterma, aquest factor valdria 1).
%   1/(1 - pg/p0)  -> l'ampolla no es pot buidar del tot: el gas que hi queda a pg no serveix per
%                     empènyer, però també s'ha de portar. Com més alta és p0 respecte de pg, menys pesa.
g   = in.gas;
p0  = in.p_amp0;                                   % [Pa] pressió inicial de l'ampolla
pg  = p_dip + in.dp_reg;                           % [Pa] pressió final de l'ampolla
m_gas = p_dip*V_dip/(g.R*in.T0)*g.gamma/(1 - pg/p0);   % [kg] massa de gas
V_amp = m_gas*g.R*in.T0/p0;                        % [m^3] volum total d'ampolles: el que ocupa tota la
                                                   %       massa de gas a l'inici (p0, T0), gas ideal

% Ampolles esfèriques, totes iguals (diap. 25: e >= P*2R/(4*eta_s*sigma*z - P), en mm i MPa).
% Es dimensionen amb la pressió inicial p0 (la més alta que veuen) per FS_dip, amb els mateixos marges
% que els dipòsits (eta_sigma i z).
% [HIPÒTESI] Esfèriques: màxima capacitat per massa (diap. 33). Són petites i van dins del coet,
% de manera que no afecten l'esbeltesa del vehicle.
N     = in.N_amp;
V1    = V_amp/N;                                   % [m^3] volum d'una ampolla
D_amp = (6*V1/pi)^(1/3);                           % [m] diàmetre interior
Pm    = in.FS_dip*p0/1e6;  s = in.mat_amp.sigma_y/1e6;
e_amp = Pm*(D_amp*1e3)/(4*in.eta_sigma*s*in.mat_amp.z - Pm)/1e3;   % [m] gruix
e_amp = max(e_amp, in.e_min);
m_amp1 = in.mat_amp.rho*pi*(D_amp + e_amp)^2*e_amp;   % [kg] massa d'una ampolla (closca esfèrica prima)
m_amp  = N*m_amp1;                                 % [kg] massa de totes les ampolles

liq.m_gas = m_gas;  liq.V_amp = V_amp;  liq.D_amp = D_amp;  liq.e_amp = e_amp;  liq.m_amp = m_amp;
liq.pg = pg;

%% 8. MASSA DE L'ETAPA 2
% L'etapa 2 és tot el que es llança a la separació de la càpsula: massa inert m_s2 + propergol cremat m_p2.
% Es fa de dues maneres: (a) peces CALCULADES amb la geometria dels passos anteriors, i
% (b) peces ESTIMADES (components comercials i equips), que són entrades [SUPOSICIÓ] a prova_liq.m.

% (a1) Propergol residual: el que no s'arriba a expulsar (eficiència d'expulsió, pas 6). Viatja fins al final.
m_res = (dox.m_carr - mp_ox) + (df.m_carr - mp_f);            % [kg]

% (a2) Cambra i tovera. [HIPÒTESI] Mateix model que la tovera del sòlid (pressupost_vehicle.m):
%      paret ablativa a tota la superfície interior (cambra, convergent i divergent cònic) més un
%      factor d'unions; i, a més, una carcassa d'inox 304L a la cambra i el convergent, que aguanta Pc.
t = in.tov;
ctov   = contorn_tovera(Dt, in.eps, t);                       % con o campana (t.perfil, P5_tovera)
L_div  = ctov.L_div;                                          % [m] llargada del divergent
A_cil  = pi*Dc*Lc;                                            % [m^2] cambra cilíndrica
A_conv = pi*(Dc + Dt)/2*L_conv/cosd(in.theta_conv);          % [m^2] convergent (superfície lateral)
A_div  = ctov.A_div;                                          % [m^2] divergent (superfície lateral)
m_abl  = t.f_unions*t.rho_abl*t.t_abl*(A_cil + A_conv + A_div);   % [kg] paret ablativa
% Carcassa a pressió (tema 8, diap. 26, cilindre): e >= P*D/(2*eta_s*sigma*z + P), en mm i MPa
mv     = in.mat_valv;
e_carc = max((in.FS_dip*Pc/1e6)*(Dc*1e3)/(2*in.eta_sigma*mv.sigma_y/1e6*mv.z + in.FS_dip*Pc/1e6)/1e3, t.e_min_carc);
m_carc = mv.rho*e_carc*(A_cil + A_conv);                      % [kg]
m_motor = m_abl + m_carc;                                     % [kg] cambra + tovera (sense injector)
L_motor = in.cat.L + in.cat.L_extra + Lc + L_conv + L_div;    % [m] llargada del motor (llit catalític inclòs)

% (a3) Línies d'alimentació. Diàmetre per a una velocitat del líquid fixada: A = mdot/(rho*v).
%      Gruix amb la fórmula del cilindre (diap. 26) i un mínim de fabricació.
lin = @(mdot_i, rho_i, L_i, mat) linia(mdot_i, rho_i, L_i, mat, in.v_linia, p_dip*in.FS_dip, in.eta_sigma, in.e_min_tub);
[d_lin_ox, e_lin_ox, m_lin_ox] = lin(mdot_ox, in.rho_ox, in.L_lin_ox, in.mat_lin_ox);
[d_lin_f,  e_lin_f,  m_lin_f ] = lin(mdot_f,  in.rho_f,  in.L_lin_f,  in.mat_lin_f);
m_lin = m_lin_ox + m_lin_f;

% (a4) Tub estructural (pell) de l'etapa 2: cobreix dipòsits, ampolla i cambra. La tovera divergent queda
%      dins de l'interetapa, que es compta a l'etapa 1 (par.altres.m_estructura_E1 del codi del sòlid).
%      [HIPÒTESI] Elements un darrere de l'altre, amb una folgança entre cada parell.
L_pell = dox.L + df.L + D_amp + in.cat.L + in.cat.L_extra + Lc + L_conv + in.n_folg*in.L_folg + in.L_avionica;
m_pell = in.pell.mat.rho*pi*in.pell.D*L_pell*in.pell.t;       % [kg]
L_E2   = L_pell + L_div;                                      % [m] llargada de l'etapa (amb la tovera)

% (a5) Llit catalític, a escala del llit del DLR (mateixa càrrega G -> mateixa caiguda de pressió).
c = in.cat;
D_cat  = sqrt(4*mdot_ox/(pi*c.G));                            % [m] diàmetre del llit
A_cat  = pi*D_cat^2/4;
% Malla d'argent: per m^2 de malla hi ha 2 x mesh/0.0254 metres de fil per metre (fils en dues direccions)
m_malla_m2 = 2*(c.mesh/0.0254)*pi*c.d_fil^2/4*c.rho_Ag;       % [kg/m^2]
m_Ag   = c.n_mall*m_malla_m2*A_cat;                           % [kg] argent
% Carcassa cilíndrica (tema 8, diap. 26) a la pressió d'entrada del llit
P_cat  = in.FS_dip*(Pc + dp_inj + in.dp_cat)/1e6;            % [MPa]
e_cat  = max(P_cat*(D_cat*1e3)/(2*in.eta_sigma*c.mat.sigma_y/1e6*c.mat.z - P_cat)/1e3, c.e_min);
L_cat  = c.L + c.L_extra;
m_cat_carc = c.mat.rho*pi*(D_cat + e_cat)*L_cat*e_cat + 2*c.mat.rho*pi*(D_cat/2)^2*e_cat;  % tub + 2 tapes
m_cat  = m_Ag + m_cat_carc;

% (a6) Injector: disc d'inox del diàmetre de la cambra, amb factor de col·lectors
m_inj  = in.inj.f_col*mv.rho*pi*Dc^2/4*in.inj.t;

% (a7) Separació: interpolació lineal en diàmetre (polzades) del catàleg, fracció que es queda a l'etapa 2
m_sep  = in.sep.f_E2*interp1(in.sep.D_in, in.sep.m, in.pell.D/0.0254, 'linear', 'extrap');

% (b) Components de catàleg i estimacions
v = in.valv;
m_valv = v.m_principal*v.n_principal + v.m_omplir*v.n_omplir + v.m_petita*v.n_petita;
mdot_He = m_gas*(1 - pg/p0)/tb;                               % [kg/s] cabal mitjà d'heli que passa pel regulador
m_est = m_valv + in.m_regulador + in.m_avionica;

% Total
m_calc = m_dip + m_amp + m_gas + m_res + m_motor + m_lin + m_pell + m_cat + m_inj + m_sep;
ms2    = m_calc + m_est;                                      % [kg] massa inert de l'etapa 2
mp2    = mp;                                                  % [kg] propergol cremat (pas 2)
eps_s2 = ms2/(ms2 + mp2);                                     % [-]  índex estructural (definició de §7.4)
m_E2   = ms2 + mp2;                                           % [kg] etapa 2 plena (sense la càpsula)

liq.m_res = m_res;  liq.m_motor = m_motor;  liq.L_motor = L_motor;  liq.L_div = L_div;  liq.e_carc = e_carc;
liq.d_lin_ox = d_lin_ox;  liq.d_lin_f = d_lin_f;  liq.m_lin = m_lin;  liq.L_pell = L_pell;  liq.m_pell = m_pell;
liq.m_cat = m_cat;  liq.D_cat = D_cat;  liq.m_inj = m_inj;  liq.m_sep = m_sep;  liq.m_valv = m_valv;
liq.mdot_He = mdot_He;
liq.L_E2 = L_E2;  liq.m_calc = m_calc;  liq.m_est = m_est;  liq.ms2 = ms2;  liq.mp2 = mp2;
liq.eps_s2 = eps_s2;  liq.m_E2 = m_E2;

%% 9. INJECTORS (tema 8, diap. 9-14 i exemple de la diap. 47)
% Particularitat de l'HTP/RP-1: l'HTP NO arriba líquid a la cambra. Primer passa pel llit catalític i
% s'hi descompon en vapor i oxigen calents; el RP-1 s'injecta líquid dins d'aquest gas i s'hi encén sol.
% Per tant hi ha dos injectors de líquid:
%   - HTP: placa de distribució a l'entrada del llit catalític, de dolls rectes ("shower head", diap. 13),
%          perquè el líquid es repateixi uniformement per tota la secció del llit.
%   - RP-1: dolls que xoquen entre ells de dos en dos ("self-impinging", diap. 13) dins del gas descompost,
%          per atomitzar el combustible.
% [HIPÒTESI] La caiguda de pressió de cada injector és la del pas 5 (dp_inj = 20 % de Pc).
% Cabal per un orifici (diap. 11-12):  mdot = C_D * A * sqrt(2*rho*dp)
% Velocitat del doll:                  c = C_D * sqrt(2*dp/rho)   (diap. 9: 10-60 m/s)
ij = in.inj;
A_ox = mdot_ox/(ij.Cd_ox*sqrt(2*in.rho_ox*dp_inj));     % [m^2] àrea total d'orificis d'HTP
A_f  = mdot_f /(ij.Cd_f *sqrt(2*in.rho_f *dp_inj));     % [m^2] àrea total d'orificis de RP-1
% Nombre d'orificis amb el diàmetre triat (arrodonit amunt); després es recalcula el diàmetre exacte
N_ox = ceil(A_ox/(pi*ij.d_ox^2/4));
N_f  = 2*ceil(A_f/(pi*ij.d_f^2/4)/2);                   % parell: els dolls de RP-1 van de dos en dos
d_ox = sqrt(4*A_ox/(pi*N_ox));                          % [m] diàmetre exacte de cada orifici d'HTP
d_f  = sqrt(4*A_f /(pi*N_f));                           % [m] diàmetre exacte de cada orifici de RP-1
c_ox = ij.Cd_ox*sqrt(2*dp_inj/in.rho_ox);               % [m/s] velocitat dels dolls d'HTP
c_f  = ij.Cd_f *sqrt(2*dp_inj/in.rho_f);                % [m/s] velocitat dels dolls de RP-1
% Angle dels dolls de RP-1 (diap. 14): direcció del doll resultant de dos dolls que xoquen,
%   tan(delta) = (m1*c1*sin(g1) - m2*c2*sin(g2)) / (m1*c1*cos(g1) + m2*c2*cos(g2))
% En un parell de RP-1 els dos dolls són iguals (mateix cabal i velocitat): amb angles iguals (g1 = g2)
% surt delta = 0, és a dir, el doll resultant va en la direcció de l'eix de la cambra.
g = deg2rad(ij.gamma_f);
m1 = mdot_f/N_f;
delta = atand((m1*c_f*sin(g) - m1*c_f*sin(g))/(m1*c_f*cos(g) + m1*c_f*cos(g)));   % [graus]

liq.N_ox = N_ox;  liq.N_f = N_f;  liq.d_ox = d_ox;  liq.d_f = d_f;  liq.c_ox = c_ox;  liq.c_f = c_f;
liq.A_ox = A_ox;  liq.A_f = A_f;  liq.delta = delta;

if ~isfield(in, 'mostra') || in.mostra
    fprintf('\n=== Etapa 2: motor líquid HTP98/RP-1 ===\n');
    fprintf('Encàrrec: F = %.2f kN, tb = %.1f s, Pc = %.2f MPa, O/F = %.2f, Isp = %.0f s\n', ...
            F/1e3, tb, Pc/1e6, OF, Isp);
    fprintf('\n-- 2. Cabals --\n');
    fprintf('  Cabal total     : %6.3f kg/s\n', mdot);
    fprintf('  Cabal HTP98     : %6.3f kg/s\n', mdot_ox);
    fprintf('  Cabal RP-1      : %6.3f kg/s\n', mdot_f);
    fprintf('  Propergol cremat: %6.2f kg (HTP98 %.2f kg + RP-1 %.2f kg)\n', mp, mp_ox, mp_f);
    fprintf('\n-- 3. Gola i sortida de la tovera --\n');
    fprintf('  c* real         : %6.0f m/s (eta_c* = %.2f)\n', cstar, in.eta_cstar);
    fprintf('  Gola            : At = %.2f cm2, Dt = %.1f mm\n', At*1e4, Dt*1e3);
    fprintf('  CF              : %6.3f\n', CF);
    fprintf('  Sortida         : Ae = %.1f cm2, De = %.1f mm (eps = %.0f)\n', Ae*1e4, De*1e3, in.eps);
    fprintf('  Mach de sortida : %6.2f,  Pe = %.1f kPa\n', Me, Pe/1e3);
    fprintf('\n-- 4. Cambra de combustió --\n');
    fprintf('  Volum           : Vc = %.2f L (L* = %.2f m)\n', Vc*1e3, in.Lstar);
    fprintf('  Tram cilíndric  : Lc = %.0f mm\n', Lc*1e3);
    fprintf('  Diàmetre        : Dc = %.1f mm (contracció Ac/At = %.1f)\n', Dc*1e3, eps_c);
    fprintf('  Convergent      : %.0f mm (semiangle %.0f graus)\n', L_conv*1e3, in.theta_conv);
    fprintf('\n-- 5. Pressions --\n');
    fprintf('                     HTP98     RP-1   [MPa]\n');
    fprintf('  Cambra          : %6.2f   %6.2f\n', Pc/1e6, Pc/1e6);
    fprintf('  + injectors     : %6.2f   %6.2f\n', dp_inj/1e6, dp_inj/1e6);
    fprintf('  + llit catalític: %6.2f   %6.2f\n', in.dp_cat/1e6, 0);
    fprintf('  + línies/vàlv.  : %6.2f   %6.2f\n', in.dp_lin_ox/1e6, in.dp_lin_f/1e6);
    fprintf('  = dipòsit       : %6.2f   %6.2f\n', p_ox/1e6, p_f/1e6);
    fprintf('  Pressió de treball dels dipòsits (un regulador): %.2f MPa\n', p_dip/1e6);
    fprintf('\n-- 6. Dipòsits (cilíndrics, fons Klöpper, P càlcul = %.2f MPa) --\n', P_calc/1e6);
    fprintf('                          HTP98      RP-1\n');
    fprintf('  Material              : %s | %s\n', in.mat_ox.nom, in.mat_f.nom);
    fprintf('  Massa carregada [kg]  : %7.2f   %7.2f\n', dox.m_carr, df.m_carr);
    fprintf('  Volum del dipòsit [L] : %7.2f   %7.2f\n', 1e3*dox.V, 1e3*df.V);
    fprintf('  Diàmetre ext. [mm]    : %7.0f   %7.0f\n', 1e3*dox.D, 1e3*df.D);
    fprintf('  Gruix cilindre [mm]   : %7.2f   %7.2f\n', 1e3*dox.e_cil, 1e3*df.e_cil);
    fprintf('  Gruix fons es/ey/eb   : %4.2f/%4.2f/%4.2f   %4.2f/%4.2f/%4.2f\n', ...
            1e3*[dox.e_s dox.e_y dox.e_b], 1e3*[df.e_s df.e_y df.e_b]);
    fprintf('  Gruix adoptat [mm]    : %7.2f   %7.2f\n', 1e3*dox.e, 1e3*df.e);
    fprintf('  Llargada total [mm]   : %7.0f   %7.0f\n', 1e3*dox.L, 1e3*df.L);
    fprintf('  Massa [kg]            : %7.2f   %7.2f   (total %.2f kg)\n', dox.m, df.m, m_dip);
    fprintf('  Beta (gràfic diap. 30, r/Di = 0.1): x = %.4f -> beta = %.3f (HTP) | x = %.4f -> beta = %.3f (RP-1)\n', dox.x_beta, dox.beta, df.x_beta, df.beta);
    fprintf('\n-- 7. Gas pressuritzant (%s, pressió regulada) --\n', in.gas.nom);
    fprintf('  Volum a pressuritzar : %.2f L a %.2f MPa\n', 1e3*V_dip, p_dip/1e6);
    fprintf('  Ampolla              : de %.0f MPa (inici) a %.2f MPa (final)\n', p0/1e6, pg/1e6);
    fprintf('  Massa de gas         : %.3f kg\n', m_gas);
    fprintf('  Volum d''ampolles     : %.2f L en %d ampolla(es) de %.2f L\n', 1e3*V_amp, N, 1e3*V1);
    fprintf('  Cada ampolla         : D = %.0f mm, gruix = %.2f mm (%s)\n', 1e3*D_amp, 1e3*e_amp, in.mat_amp.nom);
    fprintf('  Massa d''ampolles     : %.2f kg   (ampolles + gas: %.2f kg)\n', m_amp, m_amp + m_gas);
    fprintf('\n-- 8. Massa de l''etapa 2 --\n');
    fprintf('  CALCULAT (passos 2-7 i geometria)\n');
    fprintf('    Dipòsits (HTP + RP-1)           : %6.2f kg\n', m_dip);
    fprintf('    Ampolla + heli                  : %6.2f kg\n', m_amp + m_gas);
    fprintf('    Propergol residual (no expulsat): %6.2f kg\n', m_res);
    fprintf('    Cambra + tovera                 : %6.2f kg (ablatiu %.2f + carcassa %.2f, e = %.1f mm)\n', ...
            m_motor, m_abl, m_carc, 1e3*e_carc);
    fprintf('    Línies (HTP %.0f mm, RP-1 %.0f mm) : %6.2f kg\n', 1e3*d_lin_ox, 1e3*d_lin_f, m_lin);
    fprintf('    Tub estructural (L = %.2f m)    : %6.2f kg\n', L_pell, m_pell);
    fprintf('    Llit catalític (D = %.0f mm)      : %6.2f kg (argent %.2f + carcassa %.2f)\n', 1e3*D_cat, m_cat, m_Ag, m_cat_carc);
    fprintf('    Injector                        : %6.2f kg\n', m_inj);
    fprintf('    Separació (anell de l''etapa 2)  : %6.2f kg\n', m_sep);
    fprintf('    Subtotal calculat               : %6.2f kg\n', m_calc);
    fprintf('  CATÀLEG / ESTIMAT (prova_liq.m)\n');
    fprintf('    Vàlvules (%d princ. + %d ompl. + %d petites): %5.2f kg\n', v.n_principal, v.n_omplir, v.n_petita, m_valv);
    fprintf('    Regulador d''heli                : %6.2f kg (cabal d''heli necessari: %.1f g/s)\n', in.m_regulador, 1e3*mdot_He);
    fprintf('    Aviònica, bateries, cablejat    : %6.2f kg\n', in.m_avionica);
    fprintf('    Subtotal catàleg/estimat        : %6.2f kg\n', m_est);
    fprintf('  ---------------------------------------------\n');
    fprintf('  Massa inert m_s2                  : %6.2f kg   (P4 suposava %.1f kg)\n', ms2, in.ms2_P4);
    fprintf('  Propergol cremat m_p2             : %6.2f kg\n', mp2);
    fprintf('  Etapa 2 plena m_s2 + m_p2         : %6.2f kg   (P4: %.1f kg)\n', m_E2, in.mE2_P4);
    fprintf('  Índex estructural eps_s2          : %6.3f     (P4 suposava %.2f)\n', eps_s2, in.eps2_P4);
    fprintf('  Llargada de l''etapa 2             : %6.2f m (motor %.2f m)\n', L_E2, L_motor);
    fprintf('\n-- 9. Injectors (dp = %.2f MPa a cada un) --\n', dp_inj/1e6);
    fprintf('                          HTP98 (placa del llit)   RP-1 (dolls de 2 en 2)\n');
    fprintf('  C_D (diap. 12)        : %8.2f                %8.2f\n', ij.Cd_ox, ij.Cd_f);
    fprintf('  Àrea total [mm2]      : %8.1f                %8.1f\n', 1e6*A_ox, 1e6*A_f);
    fprintf('  Nombre d''orificis     : %8d                %8d (%d parells)\n', N_ox, N_f, N_f/2);
    fprintf('  Diàmetre [mm]         : %8.2f                %8.2f\n', 1e3*d_ox, 1e3*d_f);
    fprintf('  Velocitat del doll    : %8.1f m/s            %8.1f m/s   (diap. 9: 10-60 m/s)\n', c_ox, c_f);
    fprintf('  Angle dels dolls de RP-1: +-%.0f graus -> doll resultant a %.1f graus de l''eix\n', ij.gamma_f, delta);
    if isnan(dox.L) || isnan(df.L)
        fprintf('  ATENCIÓ: algun dipòsit és massa ample (els dos fons ja superen el volum): reduïu-ne el diàmetre.\n');
    end
end
end

function d = diposit_klopper(m_carr, rho_liq, vol_mort, D, P, mat, e_min, eta_s)
% eta_s: factor de correcció sobre el límit elàstic (exercici de la diap. 32: eta_sigma = 0.9).
% És el "0.9 sigma" que surt a les fórmules de les diapositives 25-31.
% Dipòsit cilíndric amb dos fons toroesfèrics Klöpper (DIN 28011), fórmules del tema 8, diap. 26-31.
% Les fórmules del tema són en mm i MPa: es converteix a dins i es torna en SI.
Dm = D*1e3;  Pm = P/1e6;  s = mat.sigma_y/1e6;  z = mat.z;
SR = Dm;                                           % radi interior de l'esfera del fons = D_ext (diap. 27)
% Cilindre (diap. 26)
e_cil = Pm*Dm/(2*eta_s*s*z + Pm);
Di = Dm - 2*e_cil;  r2 = SR/10;                    % radi del toroide = SR/10 (diap. 27)
% Fons (diap. 28-31): el més gran de tres criteris
e_s = Pm*Dm/(2*eta_s*s*z - 0.5*Pm);
x_beta = (0.75 + 0.2*Di/SR)*Pm/(eta_s*s);            % eix horitzontal del gràfic de beta (diap. 30)
beta   = beta_grafic(x_beta);                      % coeficient beta, corba r/Di = 0.1 (r2 = SR/10)
e_y = beta*Pm*(0.75*SR + 0.2*Di)/(eta_s*s);
e_b = (0.75*SR + 0.2*Di)*((Pm/(111*s/1.5))*(Di/r2)^0.825)^(1/1.5);
% [HIPÒTESI] Una sola planxa per a tot el dipòsit: es pren el gruix més gran, amb el mínim de fabricació.
e  = max([e_cil, e_s, e_y, e_b, e_min*1e3]);
Di = Dm - 2*e;
% Volum: líquid carregat més el volum mort
V_liq = m_carr/rho_liq;                            % [m^3]
V     = V_liq/(1 - vol_mort);                      % [m^3]
V_fons = 0.1*Di^3/1e9;                             % [m^3] volum d'un fons (diap. 27)
L_cil  = (V - 2*V_fons)/(pi*Di^2/4*1e-6);          % [m] tram cilíndric
if L_cil < 0, L_cil = NaN; end                     % els fons sols ja fan més volum que el necessari
h1 = 3.5*e;  h2 = 0.1935*SR - 0.455*e;             % [mm] alçades del fons (diap. 27)
L  = L_cil + 2*(h1 + h2)/1e3;                      % [m] llargada total
% Masses
Dr  = 1.128*sqrt(0.99*SR^2 + pi*SR*h1);            % [mm] diàmetre del disc de partida del fons (diap. 27)
m_fons = 1.1e-9*pi/4*mat.rho*Dr^2*e;               % [kg] massa d'un fons (diap. 27)
m_cil  = mat.rho*pi*(D - e/1e3)*L_cil*(e/1e3);     % [kg] virolla cilíndrica
d.m_carr = m_carr;  d.V = V;  d.D = D;  d.e_cil = e_cil/1e3;  d.e_s = e_s/1e3;  d.e_y = e_y/1e3;
d.e_b = e_b/1e3;  d.e = e/1e3;  d.L_cil = L_cil;  d.L = L;  d.m = 2*m_fons + m_cil;  d.x_beta = x_beta;  d.beta = beta;
end

function beta = beta_grafic(x)
% BETA_GRAFIC  Coeficient beta del criteri e_y dels fons Klöpper (tema 8, diap. 30), corba r/Di = 0.1.
% [SUPOSICIÓ] Punts llegits a ull del gràfic de la diapositiva (eix x logarítmic). Interpolació lineal
% en log10(x). Si voleu més precisió, torneu a llegir els punts del gràfic i substituïu-los aquí.
xg = [0.001 0.002 0.003 0.005 0.010 0.020 0.030 0.050 0.070 0.100];
bg = [1.14  1.095 1.05  0.955 0.845 0.745 0.69  0.61  0.555 0.555];
x  = min(max(x, xg(1)), xg(end));
beta = interp1(log10(xg), bg, log10(x));
end

function [d_i, e, m] = linia(mdot, rho, L, mat, v, P, eta_s, e_min)
% LINIA  Tub d'alimentació: diàmetre interior per a una velocitat v, gruix (tema 8, diap. 26) i massa.
d_i = sqrt(4*mdot/(rho*v)/pi);                                % [m] diàmetre interior
Pm  = P/1e6;  s = mat.sigma_y/1e6;
e   = max(Pm*(d_i*1e3)/(2*eta_s*s*mat.z - Pm)/1e3, e_min);    % [m] (forma amb D interior, diap. 26)
m   = mat.rho*pi*(d_i + e)*e*L;                               % [kg]
end