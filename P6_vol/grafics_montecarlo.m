function grafics_montecarlo(mc, vol, veh, mis, dir_out)
% GRAFICS_MONTECARLO  Figures del Monte Carlo: mapa d'impactes i histogrames amb els límits dels requisits.
if nargin < 5, dir_out = ''; end
f_mapa = '';  if ~isempty(dir_out), f_mapa = fullfile(dir_out, 'fig_mapa_montecarlo.png'); end
mapa_impactes(vol, veh, mis, mc, f_mapa);

v = mc.valid;  nv = sum(v);  cm = mis.cm;
blau = [0.20 0.45 0.75];
f = figure('Name', 'Monte Carlo', 'Color', 'w', 'Position', [60 60 1400 760]);
tl = tiledlayout(f, 2, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
title(tl, sprintf('Monte Carlo: %d vols — compleixen tots els requisits: %.1f %%', nv, 100*sum(mc.ok)/nv), 'FontWeight', 'bold');

histo(mc.apogeu(v)/1e3, mis.h_apog/1e3, 'requerit', 'Apogeu [km]', sum(mc.apogeu(v) < mis.h_apog - 1), 'per sota');
histo(mc.t_ug(v), cm.t_ug, 'MIS-02', 'Temps de microgravetat [s]', sum(mc.t_ug(v) < cm.t_ug), 'per sota');
histo(mc.a_max(v), cm.a_max, 'MIS-04', 'Acceleració màxima [g_0]', sum(mc.a_max(v) > cm.a_max), 'per sobre');
histo(mc.d_obj(v), mc.R_obj, 'zona rec.', 'Distància de la càpsula a l''objectiu [km]', sum(mc.fora), 'fora');

ax = nexttile(tl); hold(ax, 'on'); grid(ax, 'on'); box(ax, 'on');
col = [0.30 0.65 0.90; 0.95 0.55 0.10; 0.30 0.70 0.30];
vores = linspace(0, max(mc.d_costa(:))*1.05, 50);
for j = 1:3
    histogram(ax, mc.d_costa(v,j), vores, 'FaceColor', col(j,:), 'FaceAlpha', .65, 'DisplayName', mc.obj_stats(j).nom);
end
xline(ax, mc.d_seg, 'r--', 'TRJ-02', 'LineWidth', 1.5, 'HandleVisibility', 'off');
xlabel(ax, 'Distància a la costa [km]'); ylabel(ax, 'Vols'); legend(ax, 'Location', 'north');
title(ax, 'Impactes: distància a la costa');

ax = nexttile(tl); hold(ax, 'on'); grid(ax, 'on'); box(ax, 'on');
p = 100*sum(mc.req(v,:), 1)/nv;  n = numel(p);
etq = {'Apogeu', 'Microgravetat', 'Acceleració', 'Càpsula (mar)', 'Etapa 1 (mar)', 'Etapa 2 (mar)', 'Amaratge', 'Pressió de cambra'};
b = barh(ax, 1:n, p, 'FaceColor', 'flat');
b.CData = repmat([0.30 0.65 0.35], n, 1);  b.CData(p < 99.95, :) = repmat([0.85 0.35 0.30], sum(p < 99.95), 1);
set(ax, 'YTick', 1:n, 'YTickLabel', etq(1:n), 'YDir', 'reverse');  xlim(ax, [0 118]);
text(ax, p + 2, 1:n, compose('%.1f %%', p), 'FontSize', 9);
xlabel(ax, 'Vols que compleixen [%]'); title(ax, 'Compliment per requisit');

if ~isempty(dir_out)
    if ~exist(dir_out, 'dir'), mkdir(dir_out); end
    estil_figura(f, 17.4, 11, fullfile(dir_out, 'fig_montecarlo.pdf'));
end

    function histo(x, lim, nom_lim, etiqueta, nfail, paraula)
        a = nexttile(tl); hold(a, 'on'); grid(a, 'on'); box(a, 'on');
        histogram(a, x, 30, 'FaceColor', blau);
        xline(a, lim, 'r--', sprintf('%s %.0f', nom_lim, lim), 'LineWidth', 1.5);
        r = [min([x; lim]) max([x; lim])];  d = max(0.08*diff(r), 0.5);  xlim(a, r + [-d d]);
        xlabel(a, etiqueta); ylabel(a, 'Vols');
        title(a, sprintf('%.1f \\pm %.1f — %s: %d (%.1f %%)', mean(x), std(x), paraula, nfail, 100*nfail/numel(x)));
    end
end
