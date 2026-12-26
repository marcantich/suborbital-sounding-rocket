function vol = simula_vol(veh, cf, mis, pert)
% SIMULA_VOL  Simulació de tot el vol del vehicle dissenyat (fase P6).
%
% Model (mateixes hipòtesis de base que P1-P2: H-01 massa puntual al pla vertical del cercle màxim,
% H-04 Terra esfèrica no rotant amb gravetat mu/r^2, H-05 atmosfera ISA + US76), però amb el vehicle real:
%   - etapa 1: empenyiment del motor sòlid a partir de Pc(t) i del cabal simulats (dissenya_vehicle) i de la
%     pressió exterior a cada altitud (empenyiment_vol); massa m0 - integral del cabal;
%   - separació de l'etapa 1 (cau el motor buit + interetapa + propergol residual), coast, encesa de l'etapa 2;
%   - etapa 2: empenyiment constant al buit menys pa*Ae, cabal constant; apagada per esgotament o quan
%     l'apogeu previst arriba a l'objectiu; a l'apagada se separa la càpsula (H-03);
%   - càpsula: vol balístic amb arrossegament, apogeu, reentrada, paracaigudes pilot i principal, amaratge;
%   - etapes gastades: vol balístic (girant) fins a l'impacte.
% Arrossegament amb Cd(M) per configuració (model_aero) i l'àrea frontal de cada tram.
% Guiat: 'recta' (empenyiment al llarg de la recta d'elevació; el guiat compensa la gravetat normal, que
% resta empenyiment axial, com a P2) o 'gravity_turn' (rampa i després empenyiment al llarg de la velocitat).
%
% Marc: 2D geocèntric; la plataforma és a r = [0; Re], x en la direcció de tir (azimut), z vertical.
%
%   pert (opcional, Monte Carlo): kI1, kI2 (factors d'empenyiment), kCd, km (masses inerts),
%                                 d_elev, d_az [graus]; sense_aire (validació al buit)
if nargin < 4, pert = struct; end
sense_aire = camp(pert, 'sense_aire', false);        % només per a valida_simulador.m (vol al buit)
kI1 = camp(pert, 'kI1', 1);  kI2 = camp(pert, 'kI2', 1);  kCd = camp(pert, 'kCd', 1);  km = camp(pert, 'km', 1);
Re = mis.Re;  mu = mis.mu;  g0 = mis.g0;

%% Configuració del llançament
if ischar(cf.elevacio), elev = mis.alpha; else, elev = cf.elevacio; end
if ischar(cf.azimut),   az = mis.beta;    else, az = cf.azimut;     end
if ischar(cf.h_objectiu), h_obj = mis.h_apog; else, h_obj = cf.h_objectiu; end
if cf.ajusta_elevacio && ~isfield(pert, 'sense_ajust')
    p2 = pert;  p2.sense_ajust = true;  c2 = cf;  c2.ajusta_elevacio = false;
    f  = @(e) abast(e) - mis.d;
    elev = fzero(f, [max(elev - 12, 45), min(elev + 12, 89.5)], optimset('TolX', 1e-3));
end
elev = elev + camp(pert, 'd_elev', 0);
az   = az   + camp(pert, 'd_az', 0);
u    = [cosd(elev); sind(elev)];
r0   = [0; Re];

%% Etapes
par = veh.par;
T1.At = veh.E1.At;  T1.eps = veh.E1.eps;  T1.gn = par.prop.gamma_n;  T1.etaCF = par.eta.CF;
T1.pre = pr_de_eps(T1.gn, T1.eps);
tE  = veh.E1.t(:);  [tE, iu] = unique(tE);  PcE = veh.E1.Pc(iu);  mdE = veh.E1.mdot(iu);
mexp = cumtrapz(tE, mdE);
PcI  = griddedInterpolant(tE, PcE, 'linear', 'nearest');
mxI  = griddedInterpolant(tE, mexp, 'linear', 'nearest');
T2.F_vac = veh.E2.F_vac*kI2;  T2.Ae = veh.E2.Ae;
md2 = veh.E2.mdot;  tb2 = veh.E2.tb;

ms1 = veh.E1.ms*km;  ms2 = veh.E2.ms*km;  mfl = veh.m_fl;
m0  = mfl + veh.E2.mp + ms2 + veh.E1.mp + ms1;
m2  = mfl + veh.E2.mp + ms2;
A1  = veh.E1.A;  A2 = veh.E2.A;
CdA_E1 = cf.Cd_volteig*veh.E1.L*veh.E1.D*kCd;
if isfield(cf, 'E1_estable') && cf.E1_estable                  % etapa 1 gastada estabilitzada per les aletes:
    CdA_E1 = cf.Cd_E1_estable*veh.E1.A*kCd;                    % vola de cara, Cd referit a l'àrea frontal
end
CdA_E2 = cf.Cd_volteig*veh.E2.L*veh.E2.D*kCd;
guiaP = 'recta';  if strcmpi(cf.guiat, 'gravity_turn'), guiaP = 'gt'; end
CdV = model_aero('vehicle', cf);  CdC = model_aero('capsula', cf);

%% 1. Combustió de l'etapa 1
P = base('vehicle', A1, guiaP);
P.F = @(t, pa) kI1*empenyiment_vol(1, T1, PcI(t), pa);
if isfield(veh.E1, 'F_fun'), P.F = @(t, pa) veh.E1.F_fun(t); end    % només per a valida_simulador.m
P.m = @(t) m0 - mxI(t);
t_bo1 = tE(end);
seg = integra('Etapa 1', P, [0 t_bo1], [r0; 0; 0], []);

%% 2. Final de combustió -> separació 1 (encara units)
P = base('vehicle', A1, 'lliure');  m_bo1 = m0 - mexp(end);  P.m = @(t) m_bo1;
seg(end+1) = integra('Coast E1', P, seg(end).t(end) + [0 cf.t_sep1], seg(end).y(end,:)', []);
t_s1 = seg(end).t(end);  y_s1 = seg(end).y(end,:)';

% Etapa 1 gastada
P = base('CdA', 0, 'lliure');  P.CdA = CdA_E1;  m_E1g = ms1 + veh.E1.m_res;  P.m = @(t) m_E1g;
E1g = integra('Etapa 1 gastada', P, [t_s1 t_s1 + 2000], y_s1, @ev_terra);

%% 3. Coast fins a l'encesa de l'etapa 2
P = base('vehicle', A2, 'lliure');  P.m = @(t) m2;
seg(end+1) = integra('Coast', P, t_s1 + [0 max(cf.t_coast, 1e-3)], y_s1, []);
t_ig2 = seg(end).t(end);  y_ig2 = seg(end).y(end,:)';

%% 4. Combustió de l'etapa 2 (i, si cal, apagada a l'apogeu objectiu)
guia2 = 'lliure';  if strcmp(guiaP, 'recta'), guia2 = 'recta'; end
PE2 = base('vehicle', A2, guia2);
PE2.F = @(t, pa) empenyiment_vol(2, T2, [], pa);
PE2.m = @(t) m2 - md2*(t - t_ig2);
PC = base('capsula', A2, 'lliure');  PC.m = @(t) mfl;
tc = tb2;  arriba = true;
if strcmpi(cf.apagada_E2, 'apogeu')
    fh = @(x) apogeu_amb_tall(x) - h_obj;
    if fh(tb2) < 0
        arriba = false;                                   % ni cremant-ho tot s'arriba a l'objectiu
    else
        tc = fzero(fh, [min(1, tb2/2) tb2], optimset('TolX', 1e-3));
    end
end
seg(end+1) = integra('Etapa 2', PE2, t_ig2 + [0 tc], y_ig2, []);
t_c2 = seg(end).t(end);  y_c2 = seg(end).y(end,:)';
mp2_cremat = md2*tc;

% Etapa 2 gastada (amb el propergol que no s'ha cremat)
P = base('CdA', 0, 'lliure');  P.CdA = CdA_E2;  m_E2g = ms2 + veh.E2.mp - mp2_cremat;  P.m = @(t) m_E2g;
E2g = integra('Etapa 2 gastada', P, [t_c2 t_c2 + 2000], y_c2, @ev_terra);

%% 5. Càpsula: pujada, apogeu, baixada, paracaigudes, amaratge
seg(end+1) = integra('Càpsula (pujada)', PC, [t_c2 t_c2 + 2000], y_c2, @ev_apogeu);
seg(end+1) = integra('Càpsula (baixada)', PC, seg(end).t(end) + [0 2000], seg(end).y(end,:)', @ev_drogue);
if mach_de(seg(end).y(end,:)') > 0.9                    % encara supersònica: s'espera a M < 0.9
    seg(end+1) = integra('Càpsula (baixada)', PC, seg(end).t(end) + [0 2000], seg(end).y(end,:)', @ev_mach);
end
t_d = seg(end).t(end);
P = PC;  P.CdS = @(t) cf.CdS_drogue*min(1, (t - t_d)/cf.t_infl_drogue);  P.maxstep = 0.02;
seg(end+1) = integra('Paracaigudes pilot', P, [t_d t_d + 5000], seg(end).y(end,:)', @ev_main);
t_m = seg(end).t(end);
P = PC;  P.CdS = @(t) cf.CdS_drogue + (cf.CdS_main - cf.CdS_drogue)*min(1, (t - t_m)/cf.t_infl_main);  P.maxstep = 0.02;
seg(end+1) = integra('Paracaigudes principal', P, [t_m t_m + 5000], seg(end).y(end,:)', @ev_terra);

%% 6. Resultats
vol = resultats(seg, E1g, E2g);
vol.elev = elev;  vol.az = az;  vol.h_obj = h_obj;  vol.m0 = m0;  vol.pert = pert;
vol.E2_tall = tc;  vol.E2_arriba = arriba;  vol.E2_marge_prop = veh.E2.mp - mp2_cremat;
vol.t = struct('bo1', t_bo1, 's1', t_s1, 'ig2', t_ig2, 'c2', t_c2, 'drogue', t_d, 'main', t_m);

%% ---------------- funcions niuades ----------------
    function P = base(aero, A, guia)
        P = struct('aero', aero, 'A', A, 'CdA', 0, 'guia', guia, 'CdS', [], ...
                   'F', @(t, pa) 0, 'm', @(t) 1, 'maxstep', cf.maxstep);
        if ~any(strcmp(guia, {'recta', 'gt'})), P.maxstep = 1; end
    end

    function [dy, info] = dinamica(t, y, P)
        r = y(1:2);  v = y(3:4);  rn = norm(r);  h = rn - Re;  V = norm(v);
        [rho, pa, ~, as] = atmosfera(h);
        if sense_aire, rho = 0;  pa = 0; end
        M = V/as;  q = 0.5*rho*V^2;
        g = -mu*r/rn^3;
        m = P.m(t);
        switch P.aero
            case 'CdA',     cda = P.CdA;
            case 'vehicle', cda = kCd*CdV(M)*P.A;
            case 'capsula', cda = kCd*CdC(M)*P.A;
        end
        if ~isempty(P.CdS), cda = cda + P.CdS(t); end
        Dm = q*cda;
        F  = P.F(t, pa);
        guia = P.guia;
        if strcmp(guia, 'gt')                              % rampa fins a L_rampa, després gravity turn
            if norm(r - r0) < cf.L_rampa, guia = 'rampa'; else, guia = 'lliure'; end
        end
        switch guia
            case 'lliure'
                if V > 1e-6, vh = v/V; else, vh = u; end
                a = (F - Dm)/m*vh + g;
            otherwise                                      % 'recta' (guiat) o 'rampa' (el rail fa la força normal)
                gpar = dot(g, u);  gperp = norm(g - gpar*u);
                if strcmp(guia, 'recta'), Fax = sqrt(max(F^2 - (m*gperp)^2, 0)); else, Fax = F; end
                apar = (Fax - Dm)/m + gpar;
                if dot(v, u) <= 1e-9 && apar < 0, apar = 0; end      % a la plataforma fins que F > pes
                a = apar*u;                                 % sense acceleració normal: la recta es manté
        end
        dy = [v; a];
        if nargout > 1
            info = [h, V, M, q, norm(a - g)/g0, F, Dm, m, rho];
        end
    end

    function s = integra(nom, P, tspan, y0, ev)
        o = odeset('RelTol', cf.reltol, 'AbsTol', [1e-2 1e-2 1e-4 1e-4], 'MaxStep', P.maxstep);
        if ~isempty(ev), o = odeset(o, 'Events', ev); end
        if ~isempty(ev) && norm(y0(1:2)) - Re < 0.5 && tspan(1) > 1    % ja és a terra (p. ex. vol al buit)
            T = tspan(1);  Y = y0(:)';
        else
            [T, Y] = ode45(@(t, y) dinamica(t, y, P), tspan, y0, o);
        end
        I = zeros(numel(T), 9);
        for k = 1:numel(T), [~, I(k,:)] = dinamica(T(k), Y(k,:)', P); end
        s = struct('nom', nom, 't', T, 'y', Y, 'info', I);
    end

    function h = apogeu_amb_tall(x)
        s1 = integra('E2', PE2, t_ig2 + [0 x], y_ig2, []);
        s2 = integra('C', PC, [s1.t(end) s1.t(end) + 2000], s1.y(end,:)', @ev_apogeu);
        h  = max(s2.info(:,1));
    end

    function d = abast(e)
        c2.elevacio = e;  vv = simula_vol(veh, c2, mis, p2);  d = vv.capsula.s_imp;
    end

    function M = mach_de(y)
        [~, ~, ~, as] = atmosfera(norm(y(1:2)) - Re);  M = norm(y(3:4))/as;
    end

    function [val, term, dir] = ev_terra(t, y), val = norm(y(1:2)) - Re + (t < 1);  term = 1;  dir = -1; end
    function [val, term, dir] = ev_apogeu(~, y), val = dot(y(1:2), y(3:4));  term = 1;  dir = -1; end
    function [val, term, dir] = ev_drogue(~, y), val = norm(y(1:2)) - Re - cf.h_drogue;  term = 1;  dir = -1; end
    function [val, term, dir] = ev_mach(~, y)                  % M < 0.9 (o arriba a terra sense frenar)
        val = [mach_de(y) - 0.9; norm(y(1:2)) - Re];  term = [1; 1];  dir = [-1; -1];
    end
    function [val, term, dir] = ev_main(~, y)
        val = [norm(y(1:2)) - Re - cf.h_main; norm(y(1:2)) - Re];  term = [1; 1];  dir = [-1; -1];
    end

    function R = resultats(seg, E1g, E2g)
        R.seg = seg;
        R.cami = ajunta(seg);
        R.E1g = punt_impacte(E1g);  R.E2g = punt_impacte(E2g);
        c = R.cami;
        [R.apogeu, ia] = max(c.h);  R.t_apogeu = c.t(ia);
        % Microgravetat (MIS-02/03): interval al voltant de l'apogeu, amb la càpsula sola, en què a < 1e-3 g0
        ic = find(strcmp(c.fase, 'Càpsula (pujada)') | strcmp(c.fase, 'Càpsula (baixada)'));
        ok = false(size(c.t));  ok(ic) = c.a(ic) < 1e-3;
        i1 = ia;  while i1 > 1 && ok(i1-1), i1 = i1 - 1; end
        i2 = ia;  while i2 < numel(c.t) && ok(i2+1), i2 = i2 + 1; end
        R.t_ug = ok(ia)*(c.t(i2) - c.t(i1));  R.t_ug_ini = c.t(i1);  R.h_ug_ini = c.h(i1);
        sobre = c.h >= mis.h_ug;  R.t_sobre_hug = 0;
        if any(sobre), R.t_sobre_hug = c.t(find(sobre, 1, 'last')) - c.t(find(sobre, 1)); end
        % Acceleració màxima de l'experiment per fase (MIS-04)
        fases = unique(c.fase, 'stable');
        R.a_fase = struct();
        for k = 1:numel(fases)
            ii = strcmp(c.fase, fases{k});
            nom = regexprep(regexprep(fases{k}, {'à', 'ó'}, {'a', 'o'}), '[^A-Za-z0-9]+', '_');
            nom = regexprep(nom, '_$', '');
            R.a_fase.(nom) = max(c.a(ii));
        end
        R.a_max = max(c.a(c.t > 0.5));
        [R.q_max, iq] = max(c.q);  R.h_qmax = c.h(iq);  R.M_max = max(c.M);
        R.capsula = punt_impacte(struct('t', c.t, 'y', c.y));
        R.bo1 = estat(seg(1));  R.c2 = estat(seg(4));
    end

    function c = ajunta(seg)
        c.t = [];  c.y = [];  I = [];  c.fase = {};
        for k = 1:numel(seg)
            c.t = [c.t; seg(k).t];  c.y = [c.y; seg(k).y];  I = [I; seg(k).info]; %#ok<AGROW>
            c.fase = [c.fase; repmat({seg(k).nom}, numel(seg(k).t), 1)]; %#ok<AGROW>
        end
        c.h = I(:,1);  c.V = I(:,2);  c.M = I(:,3);  c.q = I(:,4);  c.a = I(:,5);  c.F = I(:,6);
        c.D = I(:,7);  c.m = I(:,8);
        c.s = Re*atan2(c.y(:,1), c.y(:,2));                 % distància sobre el terra des de la plataforma
    end

    function p = punt_impacte(s)
        y = s.y(end,:);
        p.t_imp = s.t(end);  p.s_imp = Re*atan2(y(1), y(2));  p.V_imp = norm(y(3:4));
        [p.lat, p.lon] = geo_dir(mis.pad, az, p.s_imp, Re);
        p.h = hypot(s.y(:,1), s.y(:,2)) - Re;  p.s = Re*atan2(s.y(:,1), s.y(:,2));  p.t = s.t;
    end

    function e = estat(s)
        y = s.y(end,:);  r = y(1:2)';  v = y(3:4)';
        e.t = s.t(end);  e.h = norm(r) - Re;  e.V = norm(v);  e.M = s.info(end,3);
        e.gam = asind(dot(r, v)/(norm(r)*norm(v)));        % angle de trajectòria respecte de l'horitzontal local
    end
end

function v = camp(s, f, d)
if isfield(s, f), v = s.(f); else, v = d; end
end
