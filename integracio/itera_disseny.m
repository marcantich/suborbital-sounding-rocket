function res = itera_disseny(mis, cv, cf, opc)
% ITERA_DISSENY  Iteració 3 automàtica (opcional): tanca el bucle entre el dimensionament (P4-P5) i el vol (P6).
%
% Per a cada combinació de paràmetres de disseny (opc.D1, opc.dv2, opc.Pc_max), busca pel mètode del tir el
% Delta v_ideal que fa que l'apogeu simulat sigui l'objectiu (cf.h_objectiu, per defecte el de P1), redimensiona
% tot el vehicle amb aquest Delta v (dissenya_vehicle) i el verifica (simula_vol + verifica_vol).
% Torna la taula de resultats (amb el motiu de cada descart) i el millor disseny.
% Selecció del millor, entre els que compleixen els requisits de missió i de motor:
%   1. si n'hi ha cap que també compleixi l'impacte de les etapes (TRJ-02), només es consideren aquests;
%   2. els que tenen una m0 a menys de opc.tol_m0 (per defecte 1 %) de la mínima es consideren empatats
%      (aquesta diferència és dins la incertesa del predimensionament) i es tria el més curt.
%   Amb opc.tol_m0 = 0 es tria estrictament la m0 mínima.
%
%   opc.D1, opc.dv2, opc.Pc_max : vectors de valors a provar (per defecte, els de cv)
%   opc.repartiment : 'dv2_fix' (l'increment de Delta v va tot a l'etapa 1) | 'proporcional'
%   opc.marge_apogeu : [m] apogeu objectiu = h_objectiu + marge (per defecte 0)
%   opc.objectiu : 'apogeu' (per defecte: l'apogeu de P1, que porta el llindar h_ug = 85 km i els marges de H-13)
%                  't_ug'   (el temps real amb a < 1e-3 g0 calculat al simulador ha de ser opc.t_ug_obj, per
%                            defecte el de MIS-02; és el requisit físic, sense el llindar conservador de P1)
if nargin < 4, opc = struct; end
if ~isfield(opc, 'objectiu'), opc.objectiu = 'apogeu'; end
if ~isfield(opc, 't_ug_obj'), opc.t_ug_obj = mis.cm.t_ug; end
if ~isfield(opc, 'D1'), opc.D1 = cv.D1; end
if ~isfield(opc, 'dv2'), opc.dv2 = cv.dv2; end
if ~isfield(opc, 'Pc_max'), opc.Pc_max = cv.Pc_max; end
if ~isfield(opc, 'repartiment'), opc.repartiment = 'dv2_fix'; end
if ~isfield(opc, 'marge_apogeu'), opc.marge_apogeu = 0; end
if ~isfield(opc, 'tol_m0'), opc.tol_m0 = 0.01; end
if ischar(cf.h_objectiu), h_obj = mis.h_apog; else, h_obj = cf.h_objectiu; end
h_obj = h_obj + opc.marge_apogeu;
c_tir = cf;  c_tir.apagada_E2 = 'esgotament';             % al tir, l'etapa 2 crema tot el propergol

[A, B, C] = ndgrid(opc.D1, opc.dv2, opc.Pc_max);
n = numel(A);
T = nan(n, 19);  dis = cell(n, 1);  motiu = strings(n, 1);
if strcmpi(opc.objectiu, 't_ug')
    obj = opc.t_ug_obj;  tol = 0.2;
    fprintf('\n=== Iteració 3: %d combinacions (objectiu: t_ug = %.1f s amb a < 1e-3 g0) ===\n', n, obj);
else
    obj = h_obj;  tol = 100;
    fprintf('\n=== Iteració 3: %d combinacions (objectiu: apogeu %.2f km) ===\n', n, h_obj/1e3);
end
fprintf('   D1    dv2   Pc   | dv_ideal  m0[kg]  L[m]  | apogeu  t_ug  a_max  a1    J    | compleix\n');
for k = 1:n
    c = cv;  c.D1 = A(k);  c.dv2 = B(k);  c.Pc_max = C(k);
    dv0 = mis.dv_ideal;
    % Es tira a obj + tol: com que s'atura a menys de tol, el disseny convergit queda sempre per sobre del
    % requisit (si es tirés a obj, podria quedar uns metres per sota i verifica_vol el rebutjaria).
    f = @(dv) apogeu_de(dv, c, dv0) - (obj + tol);
    try
        lo = dv0;  flo = f(lo);  hi = dv0 + 500;  fhi = f(hi);
        while fhi < 0 && hi < dv0 + 2000, lo = hi; flo = fhi; hi = hi + 500; fhi = f(hi); end
        while flo > 0 && lo > dv0 - 1000, hi = lo; fhi = flo; lo = lo - 300; flo = f(lo); end   % el disseny sobra
        if fhi < 0, error('no s''arriba a l''objectiu ni amb +2000 m/s'); end
        if flo > 0, error('se supera l''objectiu fins i tot amb -1000 m/s'); end
        dv = regula_falsi(f, lo, hi, flo, fhi, tol);
        c2 = ajusta(c, dv, dv0, opc.repartiment);
        veh = dissenya_vehicle(c2, mis, false);
        vol = simula_vol(veh, cf, mis);
        ver = verifica_vol(vol, veh, mis, false);
        okm = veh.ver_motor.ok_obligatoris;
        if strcmpi(opc.objectiu, 't_ug'), ver.ok_missio = ver.ok_fisic; end
        T(k,:) = [A(k) B(k) C(k)/1e6 dv veh.m0 veh.L_total vol.apogeu/1e3 vol.t_ug vol.a_max ...
                  max(veh.sim_E1.a_sens) veh.mot.J ver.ok_etapes okm ver.ok_missio && okm c2.dv2 ...
                  ver.d_costa(2) ver.d_costa(3) max(veh.sim_E1.a) veh.pv.L_motor];
        dis{k} = c2;
        % Motius de descart: requisits del motor (1, 2, 3 i 5) i del vol (sense les etapes gastades)
        im = veh.ver_motor.items([1 2 3 5]);  im = im(~[im.ok]);
        txt = arrayfun(@(q) sprintf('motor: %s [%s]', strtrim(regexprep(q.nom, '\s*\[.*?\]', '')), q.valor), im, ...
                       'UniformOutput', false);
        iv = [1 2 3 4 7 8];  if strcmpi(opc.objectiu, 't_ug'), iv = [2 3 4 7 8]; end
        iq = ver.items(iv);  iq = iq(~[iq.ok]);
        txt = [txt(:); arrayfun(@(q) sprintf('vol: %s [%s]', q.criteri, q.valor), iq(:), 'UniformOutput', false)];
        motiu(k) = strjoin(string(txt), '; ');
    catch err
        motiu(k) = "inviable: " + err.message;
        T(k,1:3) = [A(k) B(k) C(k)/1e6];
        fprintf('   %.2f %5.0f %4.1f | inviable: %s\n', A(k), B(k), C(k)/1e6, err.message);  continue
    end
    fprintf('   %.2f %5.0f %4.1f | %7.1f  %6.1f  %4.2f | %6.1f  %5.1f  %5.2f  %4.2f  %4.2f | %s\n', ...
            T(k,1:11), si(T(k,14)));
end
res.taula = array2table(T, 'VariableNames', {'D1_m','dv2_m_s','Pc_MPa','dv_ideal_m_s','m0_kg','L_m', ...
    'apogeu_km','t_ug_s','a_max_g0','a1_max_g0','J','etapes_ok','motor_ok','compleix','dv2_final_m_s', ...
    'd_costa_E1_km','d_costa_E2_km','a1_sense_D_g0','L_motor_E1_m'});
% compleix = missió (apogeu, t_ug, 10 g0, impacte de la càpsula, amaratge, Pc) + requisits del motor sòlid;
% etapes_ok = impacte de les etapes gastades a més de 10 km de la costa (TRJ-02), es mostra a part.
res.taula.motiu_descart = motiu;
res.dissenys = dis;

desc = find(T(:,14) ~= 1);
if ~isempty(desc)
    fprintf('\nDissenys descartats i per què:\n');
    for k = desc'
        fprintf('   D1 %.2f, dv2 %4.0f, Pc %.1f: %s\n', A(k), B(k), C(k)/1e6, motiu(k));
    end
end

valid = find(T(:,14) == 1);
if isempty(valid)
    res.millor = [];
    fprintf('>> Cap combinació compleix tots els requisits.\n');
else
    cand = valid(T(valid,12) == 1);                       % també compleixen l'impacte de les etapes (TRJ-02)
    etapes_ok = ~isempty(cand);
    if ~etapes_ok, cand = valid; end
    m_min  = min(T(cand,5));
    empat  = cand(T(cand,5) <= m_min*(1 + opc.tol_m0));
    [~, i] = sortrows(T(empat, [6 5]));                   % el més curt; si cal, el més lleuger
    j = empat(i(1));
    res.millor = dis{j};  res.i_millor = j;
    fprintf('\nDissenys que compleixen (selecció):\n');
    fprintf('   D1    dv2  | m0[kg]  dif. m0   L[m]  a_max    J   TRJ-02 etapes\n');
    for k = valid'
        marca = '';  if k == j, marca = '   <== triat'; end
        fprintf('   %.2f %5.0f | %6.1f  %+6.2f %%  %5.2f  %5.2f  %4.2f   %s%s\n', T(k,1), T(k,15), T(k,5), ...
                100*(T(k,5)/m_min - 1), T(k,6), T(k,9), T(k,11), si(T(k,12)), marca);
    end
    if numel(empat) > 1
        fprintf(['   Criteri: %d dissenys a menys del %.1f %% de la m0 mínima (%.1f kg) = empat en massa; ' ...
                 'es tria el més curt.\n'], numel(empat), 100*opc.tol_m0, m_min);
    else
        fprintf('   Criteri: m0 mínima (cap altre disseny a menys del %.1f %%).\n', 100*opc.tol_m0);
    end
    fprintf('>> Millor disseny: D1 = %.2f m, dv2 = %.0f m/s, Pc = %.1f MPa, dv_ideal = %.1f m/s, m0 = %.1f kg, L = %.2f m\n', ...
            T(j,1), T(j,15), T(j,3), T(j,4), T(j,5), T(j,6));
    if ~etapes_ok
        fprintf('   ATENCIÓ: cap disseny de la malla compleix TRJ-02 per a les etapes gastades.\n');
    end
end

    function h_ap = apogeu_de(x_dv, c_in, x_ref)
        c_tmp = ajusta(c_in, x_dv, x_ref, opc.repartiment);
        v_tmp = dissenya_vehicle(c_tmp, mis, false);
        o_tmp = simula_vol(v_tmp, c_tir, mis);
        if strcmpi(opc.objectiu, 't_ug'), h_ap = o_tmp.t_ug; else, h_ap = o_tmp.apogeu; end
    end
end

function x = regula_falsi(f, a, b, fa, fb, tol)
% Mètode de la regula falsi (Illinois): arrel de f a [a, b] amb f(a) < 0 < f(b); para quan |f| < tol.
for it = 1:30
    x  = b - fb*(b - a)/(fb - fa);  fx = f(x);
    if abs(fx) < tol || abs(b - a) < 1, return, end
    if fx*fb < 0, a = b;  fa = fb;  else, fa = fa/2;  end
    b = x;  fb = fx;
end
end

function cc = ajusta(c, dv, dv0, repartiment)
cc = c;  cc.dv_ideal = dv;
if strcmpi(repartiment, 'proporcional'), cc.dv2 = c.dv2*dv/dv0; end
end

function s = si(x)
if x == 1, s = 'SÍ'; else, s = 'NO'; end
end
