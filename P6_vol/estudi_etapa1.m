function R = estudi_etapa1(parts, grans, dir_out)
% ESTUDI_ETAPA1  Pas 3 del pla: on cau l'etapa 1 gastada (TRJ-02) i què costa allunyar-la.
% Només desa a resultats/estudi_E1_<data>/ (no toca resultats/ultim ni config/millor_disseny.mat).
%
%   parts : subconjunt de {'A','B','C'}
%     A  mapa ràpid sense redissenyar (vehicle de resultats/ultim): impuls de l'etapa 1 (kI1), massa inert de
%        l'etapa 1 (P4 / pressupost), etapa gastada girant / estable i elevació.
%     B  redisseny complet amb itera_disseny: D1 (més ample) x Delta v2 (menys Delta v2 = etapa 1 més llarga),
%        apogeu de P1 com a objectiu, per a cada gra de la llista 'grans'.
%     C  etapa 1 sobredimensionada: Delta v_ideal creixent amb Delta v2 fix (tot l'excés a l'etapa 1) i
%        apagada de l'etapa 2 a l'apogeu objectiu.
%   grans : cell de structs de gra (camps de cv.gra + opcionals extrems_inhibits, N_segments); per defecte
%           el gra de config_vehicle.
if nargin < 1 || isempty(parts), parts = {'A', 'C'}; end
arrel = fileparts(fileparts(mfilename('fullpath')));
if nargin < 3 || isempty(dir_out)
    dir_out = fullfile(arrel, 'resultats', ['estudi_E1_' char(datetime('now', 'Format', 'yyyyMMdd_HHmm'))]);
end
if ~exist(dir_out, 'dir'), mkdir(dir_out); end
S  = load(fullfile(arrel, 'resultats', 'ultim', 'resultats.mat'), 'veh', 'mis');
veh0 = S.veh;  mis = S.mis;
cf0  = config_vol();
cv0  = config_vehicle();
if nargin < 2 || isempty(grans), grans = {cv0.gra}; end
R = struct();

%% A. Mapa ràpid
if any(strcmpi(parts, 'A'))
    kI = [0.85 1.00 1.15 1.30];  ms = [veh0.E1.ms_P4 veh0.E1.ms_pressupost];  est = [false true];  el = [74 70 66];
    [a1, a2, a3, a4] = ndgrid(kI, ms, est, el);  n = numel(a1);
    A = nan(n, 13);
    fprintf('\n=== A. Mapa ràpid (%d vols) ===\n', n);
    for k = 1:n
        v = veh0;  v.E1.ms = a2(k);
        c = cf0;  c.E1_estable = a3(k);  c.elevacio = a4(k);
        p = struct('kI1', a1(k));
        vol = simula_vol(v, c, mis, p);
        ver = verifica_vol(vol, v, mis, false);
        A(k,:) = [a1(k) a2(k) a3(k) a4(k) vol.m0 vol.bo1.V vol.bo1.h/1e3 vol.E1g.s_imp/1e3 ver.d_costa(2) ...
                  vol.apogeu/1e3 vol.t_ug ver.d_costa(1) vol.a_max];
        fprintf('  kI1 %.2f  ms1 %5.1f  estable %d  elev %2.0f | V_bo %4.0f m/s | E1: %5.1f km (costa %5.1f) | apogeu %5.1f km\n', ...
                A(k,[1:4 6 8 9 10]));
    end
    R.A = array2table(A, 'VariableNames', {'kI1','ms1_kg','E1_estable','elev_graus','m0_kg','V_bo1_m_s','h_bo1_km', ...
        'abast_E1_km','d_costa_E1_km','apogeu_km','t_ug_s','d_costa_capsula_km','a_max_g0'});
    writetable(R.A, fullfile(dir_out, 'A_mapa_rapid.csv'));
end

%% C. Etapa 1 sobredimensionada (Delta v2 fix, apagada de l'etapa 2 a l'apogeu)
if any(strcmpi(parts, 'C'))
    dvs = [2400 2500 2600 2700 2800];
    C = nan(numel(dvs)*numel(grans)*2, 17);  k = 0;
    fprintf('\n=== C. Etapa 1 sobredimensionada ===\n');
    for ig = 1:numel(grans)
        for dv = dvs
            c = aplica_gra(cv0, grans{ig});  c.dv_ideal = dv;
            try
                v = dissenya_vehicle(c, mis, false);
            catch err
                fprintf('  gra %d dv %.0f: inviable (%s)\n', ig, dv, err.message);  continue
            end
            for e = [false true]
                k = k + 1;
                cfc = cf0;  cfc.apagada_E2 = 'apogeu';  cfc.E1_estable = e;
                vol = simula_vol(v, cfc, mis);  ver = verifica_vol(vol, v, mis, false);
                C(k,:) = [ig dv e v.m0 v.E1.mp v.pv.L_motor v.L_total max(v.sim_E1.a) max(v.sim_E1.a_sens) v.mot.J ...
                          vol.bo1.V vol.E1g.s_imp/1e3 ver.d_costa(2) vol.apogeu/1e3 vol.t_ug vol.E2_marge_prop vol.a_max];
                fprintf(['  gra %d dv %.0f estable %d | m0 %5.1f mp1 %5.1f Lmot %.2f | a sense/amb D %5.2f/%5.2f J %.2f | ' ...
                         'V_bo %4.0f | E1 costa %5.1f km | apogeu %5.1f\n'], C(k,[1:6 8:11 13 14]));
            end
        end
    end
    C = C(1:k,:);
    R.C = array2table(C, 'VariableNames', {'gra','dv_ideal','E1_estable','m0_kg','mp1_kg','L_motor_m','L_total_m', ...
        'a1_sense_D_g0','a1_amb_D_g0','J','V_bo1_m_s','abast_E1_km','d_costa_E1_km','apogeu_km','t_ug_s', ...
        'mp2_sobrant_kg','a_max_vol_g0'});
    writetable(R.C, fullfile(dir_out, 'C_etapa1_sobredimensionada.csv'));
end

%% B. Redisseny complet: D1 x Delta v2
if any(strcmpi(parts, 'B'))
    R.B = {};
    for ig = 1:numel(grans)
        g = grans{ig};
        opc = struct('D1', [0.45 0.50], 'dv2', [700 900 1100], 'Pc_max', cv0.Pc_max, ...
                     'repartiment', 'dv2_fix', 'objectiu', 'apogeu', 'tol_m0', 0.01);
        if isfield(g, 'Pc_max'), opc.Pc_max = g.Pc_max; g = rmfield(g, 'Pc_max'); end
        if isfield(g, 'D1'), opc.D1 = g.D1; g = rmfield(g, 'D1'); end
        if isfield(g, 'dv2'), opc.dv2 = g.dv2; g = rmfield(g, 'dv2'); end
        c = aplica_gra(cv0, g);
        fprintf('\n=== B. Redisseny: gra %d ===\n', ig);
        it = itera_disseny(mis, c, cf0, opc);
        Tb = it.taula;  Tb.gra = repmat(ig, height(Tb), 1);
        % Mateixos dissenys convergits amb l'etapa 1 gastada estable (aletes): només canvia on cau
        Tb.d_costa_E1_estable_km = nan(height(Tb), 1);
        cfe = cf0;  cfe.E1_estable = true;
        for k = 1:height(Tb)
            if isempty(it.dissenys{k}), continue, end
            v = dissenya_vehicle(it.dissenys{k}, mis, false);
            vol = simula_vol(v, cfe, mis);  ver = verifica_vol(vol, v, mis, false);
            Tb.d_costa_E1_estable_km(k) = ver.d_costa(2);
        end
        disp(Tb(:, {'D1_m','dv2_m_s','dv_ideal_m_s','m0_kg','L_m','a1_sense_D_g0','a1_max_g0','J', ...
                    'compleix','d_costa_E1_km','d_costa_E1_estable_km'}));
        R.B{end+1} = Tb;
        writetable(Tb, fullfile(dir_out, sprintf('B_redisseny_gra%d.csv', ig)));
    end
end
save(fullfile(dir_out, 'estudi_etapa1.mat'), 'R', 'grans', 'parts');
fprintf('\nResultats a %s\n', dir_out);
end

function c = aplica_gra(c, g)
if isfield(g, 'extrems_inhibits'), c.extrems_inhibits = g.extrems_inhibits; g = rmfield(g, 'extrems_inhibits'); end
if isfield(g, 'N_segments'), c.N_segments = g.N_segments; g = rmfield(g, 'N_segments'); end
f = fieldnames(g);
for q = 1:numel(f), c.gra.(f{q}) = g.(f{q}); end
end
