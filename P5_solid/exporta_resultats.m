function exporta_resultats(par, cfg, mot, sim, veh, p4, dir_out)
% EXPORTA_RESULTATS  Desa els resultats:
%   SRM_E1.eng          corba d'empenyiment per a OpenRocket (format RASP)
%   srm_simulacio.csv   t, Pc, F, mdot, m, a
%   srm_resum.csv       taula resum per a l'informe
%   srm_resultats.mat   totes les estructures
if ~exist(dir_out, 'dir'), mkdir(dir_out); end

% --- .eng (OpenRocket): ~80 punts, l'últim amb F = 0
i1 = find(sim.F > 0, 1);  i2 = find(sim.F > 0.01*sim.F_max, 1, 'last');
idx = unique(round(linspace(i1, i2, 80)));
tt = sim.t(idx) - sim.t(i1);  FF = sim.F(idx);
tt(1) = max(tt(1), 0.001);
fid = fopen(fullfile(dir_out, 'SRM_E1.eng'), 'w');
fprintf(fid, '; Motor solid etapa 1 - %s - generat per main_dimensionat_srm.m\n', par.prop.nom);
fprintf(fid, '; It = %.0f N s, Isp = %.1f s, Pc_max = %.2f MPa\n', sim.It, sim.Isp, sim.Pc_max/1e6);
fprintf(fid, 'SRM_E1 %.0f %.0f P %.3f %.3f CPC\n', 1e3*mot.D, 1e3*veh.L_motor, sim.m_exp, veh.m_motor_total);
fprintf(fid, '   %.4f %.1f\n', [tt(:)'; FF(:)']);
fprintf(fid, '   %.4f %.1f\n', tt(end) + 0.05, 0);
fprintf(fid, ';\n');
fclose(fid);

% --- Sèries temporals
Ts = table(sim.t, sim.Pc/1e6, sim.F/1e3, sim.mdot, sim.m, sim.a, ...
    'VariableNames', {'t_s','Pc_MPa','F_kN','mdot_kg_s','m_kg','a_g0'});
writetable(Ts, fullfile(dir_out, 'srm_simulacio.csv'));

% --- Resum
if isfield(sim, 'tr') && ~isempty(sim.tr), dvD = sim.tr.dv_D; else, dvD = NaN; end
noms ={'Diametre exterior D [m]'; 'Diametre del gra [m]'; 'Longitud del gra [m]'; 'Massa de propergol [kg]'; ...
        'Tipus de gra'; 'Diametre de gola [mm]'; 'Relacio d''arees [-]'; 'Diametre de sortida [mm]'; ...
        'Pc maxima [MPa]'; 'Pc mitjana [MPa]'; 'Temps d''accio [s]'; 'Empenyiment maxim [kN]'; ...
        'Empenyiment mitja [kN]'; 'Impuls total [kN s]'; 'Isp lliurada [s]'; 'Acceleracio maxima (F-D)/m [g0]'; ...
        'Acceleracio maxima F/m [g0]'; 'Pèrdua per arrossegament etapa 1 [m/s]'; ...
        'Propergol residual [%]'; 'Massa inert del motor [kg]'; 'eps_s1 estimada [-]'; ...
        'Massa a l''enlairament [kg]'; 'Longitud del vehicle [m]'};
vals = {mot.D; mot.D_int; mot.L; mot.mp; cfg.gra.tipus; 1e3*mot.Dt; mot.eps; 1e3*mot.De; ...
        sim.Pc_max/1e6; sim.Pc_mitja/1e6; sim.t_accio; sim.F_max/1e3; sim.F_mitja/1e3; sim.It/1e3; ...
        sim.Isp; max(sim.a_sens); sim.a_max; dvD; 100*sim.f_residual; veh.m_inert; veh.eps1; p4.m0; veh.L_total};
vals = cellfun(@(v) num2str(v, 4), vals, 'UniformOutput', false);
writetable(table(noms, vals, 'VariableNames', {'Magnitud','Valor'}), fullfile(dir_out, 'srm_resum.csv'));

save(fullfile(dir_out, 'srm_resultats.mat'), 'par', 'cfg', 'mot', 'sim', 'veh', 'p4');
fprintf('\nResultats desats a %s\n  (SRM_E1.eng per a OpenRocket, srm_resum.csv per a l''informe)\n', dir_out);
end
