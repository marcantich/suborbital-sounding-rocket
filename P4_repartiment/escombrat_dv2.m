function T = escombrat_dv2(mis, cv, dv2_vec, dir_out)
% ESCOMBRAT_DV2  Repartiment del Delta v entre etapes (iteració 2 de P4), amb el pipeline integrat.
% Per a cada dv2: dissenya_vehicle (etapa 2 tancada amb el seu bucle + motor sòlid amb el bucle P4-P5).
% Dues corbes: m0 amb l'etapa 1 de la iteració 1 (Isp1 i eps1 de config_vehicle) i m0 amb el motor sòlid
% dimensionat. (Versió integrada de dimensionat_LRE/escombrat_dv2.m: ja no cal copiar cap valor a mà.)
if nargin < 3 || isempty(dv2_vec), dv2_vec = 600:50:1300; end
if nargin < 4, dir_out = ''; end
n = numel(dv2_vec);  R = nan(n, 9);
fprintf('  dv2   eps_s2  m_E2[kg] | m0_sup[kg] | m_p1[kg]  m0[kg]  a1_max   J   | compleix\n');
for i = 1:n
    c = cv;  c.dv2 = dv2_vec(i);
    try
        veh = dissenya_vehicle(c, mis, false);
        sup = iteracio_P4(veh.par, cv.Isp1_P4, cv.eps1_P4);
        ok  = veh.ver_motor.ok_obligatoris && veh.E2.F_vac/((veh.m_fl + veh.E2.ms)*9.80665) <= 10;
        R(i,:) = [c.dv2, veh.par.p4.eps2, veh.mE2, sup.m0, veh.E1.mp, veh.m0_P4, max(veh.sim_E1.a_sens), veh.mot.J, ok];
        fprintf(' %5.0f   %.3f   %6.1f  |  %6.1f    | %6.1f  %6.1f   %5.2f  %.2f |  %d\n', R(i,:));
    catch err
        fprintf(' %5.0f   inviable: %s\n', dv2_vec(i), err.message);
    end
end
T = array2table(R, 'VariableNames', {'dv2','eps_s2','m_E2','m0_etapa1_suposada','m_p1','m0','a1_max','J','compleix'});
[m1, k1] = min(R(:,4));  m = R(:,6);  m(R(:,9) ~= 1) = inf;  [m2, k2] = min(m);
fprintf('>> Mínim amb l''etapa 1 suposada: dv2 = %.0f m/s (%.1f kg) | amb el motor sòlid: dv2 = %.0f m/s (%.1f kg)\n', ...
        R(k1,1), m1, R(k2,1), m2);
if ~isempty(dir_out)
    f = figure('Color', 'w', 'Position', [100 100 620 360]); hold on; grid on; box on;
    plot(R(:,1), R(:,4), 'b-', 'LineWidth', 1.6, 'DisplayName', sprintf('Etapa 1 suposada (I_{sp,1} = %.0f s)', cv.Isp1_P4));
    plot(R(:,1), R(:,6), 'k-', 'LineWidth', 1.2, 'DisplayName', 'Motor sòlid dimensionat');
    ok = R(:,9) == 1;  plot(R(ok,1), R(ok,6), 'ko', 'MarkerFaceColor', 'g', 'DisplayName', 'Compleix (sòlid)');
    xline(cv.dv2, 'r--', 'DisplayName', 'Adoptat');
    xlabel('\Deltav_2 [m/s]'); ylabel('m_0 [kg]'); legend('Location', 'north');
    estil_figura(f, 13, 7.5, fullfile(dir_out, 'fig_repartiment.pdf'));
end
end
