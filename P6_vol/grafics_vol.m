function grafics_vol(vol, veh, mis, dir_out)
% GRAFICS_VOL  Figures de la simulació de vol: perfil, acceleració, Mach i pressió dinàmica, impactes.
if nargin < 4, dir_out = ''; end
c = vol.cami;  t = c.t;
fases = unique(c.fase, 'stable');
col = [0.00 0.45 0.74; 0.85 0.33 0.10; 0.93 0.69 0.13; 0.49 0.18 0.56; 0.47 0.67 0.19; ...   % un color per fase
       0.30 0.75 0.93; 0.85 0.10 0.55; 0.15 0.15 0.15; 0.55 0.35 0.20; 0.50 0.50 0.50];

f1 = figure('Name', 'Vol', 'Color', 'w', 'Position', [60 60 1300 800]);
tl = tiledlayout(f1, 2, 2, 'TileSpacing', 'compact', 'Padding', 'compact');
nexttile(tl); hold on; grid on; box on;
for k = 1:numel(fases), ii = strcmp(c.fase, fases{k}); plot(t(ii), c.h(ii)/1e3, '-', 'Color', col(k,:), 'LineWidth', 2, 'DisplayName', fases{k}); end
yline(mis.h_apog/1e3, 'r--', sprintf('requerit %.1f km', mis.h_apog/1e3), 'HandleVisibility', 'off', 'LabelHorizontalAlignment', 'right');
yline(mis.h_ug/1e3, 'k:', 'h_{\mug}', 'HandleVisibility', 'off');
ylim([0 1.12*max(vol.apogeu, mis.h_apog)/1e3]); xlim([0 t(end)]);
xlabel('t [s]'); ylabel('h [km]'); title(sprintf('Altitud (apogeu %.1f km, t_{\\mug} = %.1f s)', vol.apogeu/1e3, vol.t_ug));
lg = legend('NumColumns', 4);  lg.Layout.Tile = 'south';
nexttile(tl); hold on; grid on; box on;
plot(c.s/1e3, c.h/1e3, 'k-', 'LineWidth', 1.8, 'DisplayName', 'Càpsula');
plot(vol.E1g.s/1e3, vol.E1g.h/1e3, '--', 'Color', [0.90 0.50 0.05], 'LineWidth', 1.5, 'DisplayName', 'Etapa 1 gastada');
plot(vol.E2g.s/1e3, vol.E2g.h/1e3, '--', 'Color', [0.20 0.60 0.20], 'LineWidth', 1.5, 'DisplayName', 'Etapa 2 gastada');
plot(vol.capsula.s_imp/1e3, 0, 'ko', 'MarkerFaceColor', 'k', 'HandleVisibility', 'off');
plot(vol.E1g.s_imp/1e3, 0, 's', 'Color', [0.90 0.50 0.05], 'MarkerFaceColor', [0.90 0.50 0.05], 'HandleVisibility', 'off');
plot(vol.E2g.s_imp/1e3, 0, 'd', 'Color', [0.20 0.60 0.20], 'MarkerFaceColor', [0.20 0.60 0.20], 'HandleVisibility', 'off');
ylim([0 1.12*vol.apogeu/1e3]);
xlabel('Distància sobre el terra [km]'); ylabel('h [km]'); title('Trajectòries'); legend('Location', 'northeast');
nexttile(tl); hold on; grid on; box on;
semilogy(t(t > 0.5), max(c.a(t > 0.5), 1e-5), 'k-', 'LineWidth', 1.4);  set(gca, 'YScale', 'log');
yline(10, 'r--', 'MIS-04: 10 g_0');  yline(1e-3, 'b--', 'MIS-03: 10^{-3} g_0');
ylim([1e-5 40]); xlim([0 t(end)]);
xlabel('t [s]'); ylabel('a [g_0]'); title(sprintf('Acceleració que nota l''experiment (màx. %.2f g_0)', vol.a_max));
nexttile(tl); hold on; grid on; box on;
yyaxis left;  plot(t, c.M, 'LineWidth', 1.5); ylabel('Mach [-]');
yyaxis right; plot(t, c.q/1e3, 'LineWidth', 1.5); ylabel('q [kPa]');
xlim([0 min(t(end), vol.t_apogeu + 50)]); xlabel('t [s]'); title('Mach i pressió dinàmica (ascens)');

% Mapa d'impactes (mateix format que el de P1)
f_mapa = '';  if ~isempty(dir_out), f_mapa = fullfile(dir_out, 'fig_mapa_impactes.png'); end
mapa_impactes(vol, veh, mis, [], f_mapa);

if ~isempty(dir_out)
    estil_figura(f1, 17.4, 12.5, fullfile(dir_out, 'fig_vol.pdf'));
end
end
