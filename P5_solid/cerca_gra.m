function [T, millor] = cerca_gra(par, cfg, nom1, vals1, nom2, vals2, N_malla)
% CERCA_GRA  Escombrat automàtic de dos paràmetres de forma del gra.
%
% Per a cada combinació genera el gra, en calcula el retrocés, dimensiona el motor (L i At automàtics)
% i el simula. Torna una taula ordenada i la millor combinació que compleix els requisits
% obligatoris (Pc, acceleració, propergol residual i relació gola/canal), triada pel màxim impuls total.
% Fa servir una malla més grollera (N_malla) per anar ràpid: comproveu després la millor amb la
% malla fina a la secció 4 del script principal.
%
% Exemple: cerca_gra(par, cfg, 'r_ranura', 0.55:0.05:0.80, 'amp_ranura', [0.06 0.09 0.12], 120)
if nargin < 7, N_malla = 120; end
D_int = diametre_interior(par, cfg.D, cfg.Pc_max);
n1 = numel(vals1);  n2 = numel(vals2);
res = nan(n1*n2, 9);  k = 0;
fprintf('\nCerca de gra: %d combinacions (%s x %s)\n', n1*n2, nom1, nom2);
for i = 1:n1
    for j = 1:n2
        k = k + 1;
        def = cfg.gra;  def.(nom1) = vals1(i);  def.(nom2) = vals2(j);
        try
            geo = retroces_gra(genera_gra(def, D_int, N_malla), 1);
            mot = dimensiona_motor(par, cfg, geo);
            sim = simula_amb_ascens(par, cfg, mot, geo, []);
            Pc_ok = sim.Pc_max*(1 + par.req.marge_Pc) <= par.req.Pc_lim;
            amax  = acceleracio_criteri(cfg, sim);
            ok = Pc_ok && amax <= par.req.a_max && sim.f_residual <= par.req.sliver_max && mot.J <= par.req.J_max;
            res(k,:) = [vals1(i), vals2(j), amax, sim.Pc_max/1e6, sim.Isp, 100*sim.f_residual, ...
                        sim.It/1e3, mot.L, ok];
        catch err
            res(k,1:2) = [vals1(i), vals2(j)];
            fprintf('   %s = %.3f, %s = %.3f: no vàlid (%s)\n', nom1, vals1(i), nom2, vals2(j), err.message);
        end
        fprintf('   %3d/%d  %s = %.3f  %s = %.3f  a_max = %5.2f g0  residual = %4.1f %%\n', ...
                k, n1*n2, nom1, vals1(i), nom2, vals2(j), res(k,3), res(k,6));
    end
end
T = array2table(res, 'VariableNames', {nom1, nom2, 'a_max_g0', 'Pc_max_MPa', 'Isp_s', ...
                                       'residual_pct', 'It_kNs', 'L_m', 'compleix'});
T.compleix = T.compleix == 1;
T = sortrows(T, {'compleix', 'It_kNs'}, {'descend', 'descend'});
disp(T);

millor = cfg.gra;
if any(T.compleix)
    millor.(nom1) = T.(nom1)(1);  millor.(nom2) = T.(nom2)(1);
    fprintf('Millor gra viable: %s = %.3f, %s = %.3f (I_t = %.0f kN s)\n', ...
            nom1, millor.(nom1), nom2, millor.(nom2), T.It_kNs(1));
else
    fprintf('Cap combinació compleix tots els requisits: amplieu el rang o canvieu D o Pc_max.\n');
end

% Mapa de l'acceleració màxima
A = reshape(res(:,3), n2, n1)';
figure('Name','Cerca de gra','Color','w');
imagesc(vals2, vals1, A); axis xy; colorbar; hold on;
[J, I] = meshgrid(vals2, vals1);
okm = reshape(res(:,9) == 1, n2, n1)';
plot(J(okm), I(okm), 'wo', 'MarkerSize', 10, 'LineWidth', 2);
xlabel(strrep(nom2,'_','\_')); ylabel(strrep(nom1,'_','\_'));
title('Acceleració màxima [g_0] (cercles: compleix tots els requisits)');
end
