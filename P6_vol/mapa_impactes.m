function fig = mapa_impactes(vol, veh, mis, mc, fitxer)
% MAPA_IMPACTES  Mapa (satèl·lit) dels punts de caiguda de la càpsula i de les etapes gastades, amb el
% mateix format que el mapa de P1 (mapa_impacte.m). Dues figures: el mapa general (golf de Cadis) i el
% detall de l'etapa 1 prop de la costa, amb la línia límit de seguretat (d_seg, TRJ-02).
%   mc     : [] = només el vol nominal | sortida de montecarlo_vol (núvols, el·lipses 3 sigma, cercle objectiu)
%   fitxer : (opcional) .png del mapa general; el detall es desa com a <nom>_detall.png
if nargin < 4, mc = []; end
if nargin < 5, fitxer = ''; end
C = load(fullfile(fileparts(fileparts(mfilename('fullpath'))), 'P1_P2_missio', 'dades', 'costa_golf_cadis.mat'));

col = [0.30 0.80 1.00;    % càpsula
       1.00 0.62 0.10;    % etapa 1
       0.45 1.00 0.45];   % etapa 2
mrk = {'o', 's', 'd'};
nom = {'Càpsula', 'Etapa 1', 'Etapa 2'};
nomv = [vol.capsula.lat vol.capsula.lon; vol.E1g.lat vol.E1g.lon; vol.E2g.lat vol.E2g.lon];
[tr_la, tr_lo] = geo_dir(mis.pad, vol.az, vol.cami.s, mis.Re);

% Cercle objectiu
if ~isempty(mc), R = mc.R_obj; else, R = []; end
th = linspace(0, 360, 181);
if ~isempty(R), [c_la, c_lo] = geo_dir(mis.obj, th, R*1e3*ones(size(th)), mis.Re); end

% Punts a mostrar (per als límits)
la_tot = [mis.pad(1); mis.obj(1); nomv(:,1)];  lo_tot = [mis.pad(2); mis.obj(2); nomv(:,2)];
la_st = [mis.pad(1); nomv(2,1)];               lo_st = [mis.pad(2); nomv(2,2)];      % detall: etapa 1
if ~isempty(mc)
    v = mc.valid;
    la_tot = [la_tot; mc.lat(v); mc.latE1(v); mc.latE2(v); c_la(:)];
    lo_tot = [lo_tot; mc.lon(v); mc.lonE1(v); mc.lonE2(v); c_lo(:)];
    la_st = [la_st; mc.latE1(v)];  lo_st = [lo_st; mc.lonE1(v)];
end

% Enquadraments: el general és el del mapa de P1 (tot el golf de Cadis), ampliat si cal
gran_la = [min([36.00; la_tot - 0.1]), max([37.30; la_tot + 0.1])];
gran_lo = [min([-8.10; lo_tot - 0.1]), max([-6.25; lo_tot + 0.1])];
lim_la = [min(la_st) - 0.14, max(la_st) + 0.07];           % detall: prou al sud-oest per veure la línia de seguretat
lim_lo = [min(lo_st) - 0.17, max(lo_st) + 0.10];

% Línia a d_seg de la costa (contorn de la distància, només al mar)
g_la = linspace(gran_la(1), gran_la(2), 130);
g_lo = linspace(gran_lo(1) - 0.6, gran_lo(2) + 0.6, 240);                   % el mapa pot eixamplar els límits
[LO, LA] = meshgrid(g_lo, g_la);
[mar, dc] = costa_golf(LA(:), LO(:));  dc(~mar) = 0;
M = contourc(g_lo, g_la, reshape(dc, size(LA)), mis.cm.d_seg*[1 1]);
ls_la = [];  ls_lo = [];  k = 1;
while k < size(M, 2)
    n = M(2,k);  ls_lo = [ls_lo, M(1,k+1:k+n), NaN];  ls_la = [ls_la, M(2,k+1:k+n), NaN];  k = k + n + 1; %#ok<AGROW>
end

[~, d_nom] = costa_golf(nomv(:,1), nomv(:,2));
if isempty(mc)
    tit = sprintf('Vol nominal — distància a la costa: càpsula %.1f km | etapa 1 %.1f km | etapa 2 %.1f km', d_nom);
    nom_fig = 'Mapa nominal';
else
    nv = sum(mc.valid);
    tit = sprintf('Monte Carlo (%d vols) — càpsula fora de la zona de recuperació: %d (%.1f %%) | impactes insegurs: càpsula %d, etapa 1 %d, etapa 2 %d', ...
                  nv, sum(mc.fora), 100*sum(mc.fora)/nv, arrayfun(@(o) o.n_terra + o.n_prop, mc.obj_stats));
    nom_fig = 'Mapa Monte Carlo';
end

fig = gobjects(1, 2);
for p = 1:2                                              % 1: mapa general (gran) | 2: detall (zoom)
    sufix = '';  if p == 2, sufix = ' (detall)'; end
    fig(p) = figure('Name', [nom_fig sufix], 'Color', 'w', 'Position', [40+60*(p-1) 40 1400 950-120*(p-1)]);
    tl = tiledlayout(fig(p), 1, 1, 'TileSpacing', 'compact', 'Padding', 'compact');
    title(tl, tit, 'FontWeight', 'bold');
    gx = geoaxes(tl);  hold(gx, 'on');
    geobasemap(gx, 'satellite');
    h = gobjects(0);  txt = {};
    h(end+1) = geoplot(gx, C.costa(:,2), C.costa(:,1), 'y-', 'LineWidth', 1);   txt{end+1} = 'Costa (NE 1:10M)'; %#ok<AGROW>
    h(end+1) = geoplot(gx, ls_la, ls_lo, '--', 'Color', [1 0.25 0.25], 'LineWidth', 1.3);
    txt{end+1} = sprintf('Límit de seguretat (%.0f km de la costa)', mis.cm.d_seg); %#ok<AGROW>
    h(end+1) = geoplot(gx, tr_la, tr_lo, 'w-', 'LineWidth', 1.6);               txt{end+1} = 'Traça a terra (nominal)'; %#ok<AGROW>
    if ~isempty(mc)
        LAm = [mc.lat mc.latE1 mc.latE2];  LOm = [mc.lon mc.lonE1 mc.lonE2];
        for j = 1:3
            segur = mc.valid & mc.mar(:,j) & mc.d_costa(:,j) >= mc.d_seg;
            dins = segur;  if j == 1, dins = segur & ~mc.fora; end
            h(end+1) = geoscatter(gx, LAm(dins,j), LOm(dins,j), 12, col(j,:), 'filled', mrk{j}, 'MarkerFaceAlpha', .55); %#ok<AGROW>
            txt{end+1} = sprintf('MC %s', nom{j}); %#ok<AGROW>
            if j == 1
                f = mc.valid & mc.fora;
                h(end+1) = geoscatter(gx, LAm(f,1), LOm(f,1), 18, [1 0.2 1], 'filled', 'o', 'MarkerFaceAlpha', .8); %#ok<AGROW>
                txt{end+1} = sprintf('Càpsula fora de la zona de recuperació (%d)', sum(f)); %#ok<AGROW>
            end
            o = mc.obj_stats(j);
            geoplot(gx, o.el_lat, o.el_lon, '-', 'Color', col(j,:), 'LineWidth', 1.4, 'HandleVisibility', 'off');
        end
        insegur = mc.valid & (~mc.mar | mc.d_costa < mc.d_seg);
        if any(insegur(:))
            h(end+1) = geoscatter(gx, LAm(insegur), LOm(insegur), 26, [1 0.1 0.1], 'x', 'LineWidth', 1.1); %#ok<AGROW>
            txt{end+1} = sprintf('Impactes insegurs: terra o < %.0f km (%d)', mc.d_seg, sum(insegur(:))); %#ok<AGROW>
        end
        h(end+1) = geoplot(gx, NaN, NaN, '-', 'Color', [0.7 0.7 0.7], 'LineWidth', 1.4);
        txt{end+1} = 'El·lipses 3\sigma (color de cada objecte)'; %#ok<AGROW>
        h(end+1) = geoplot(gx, c_la, c_lo, 'm-', 'LineWidth', 2);
        txt{end+1} = sprintf('Zona de recuperació (R = %.0f km)', R); %#ok<AGROW>
    end
    h(end+1) = geoplot(gx, mis.pad(1), mis.pad(2), '^', 'MarkerSize', 11, 'MarkerFaceColor', 'r', 'MarkerEdgeColor', 'k', 'LineStyle', 'none');
    txt{end+1} = 'El Arenosillo'; %#ok<AGROW>
    h(end+1) = geoplot(gx, mis.obj(1), mis.obj(2), 'mx', 'MarkerSize', 14, 'LineWidth', 2.5, 'LineStyle', 'none');
    txt{end+1} = 'Punt objectiu'; %#ok<AGROW>
    for j = 1:3
        h(end+1) = geoplot(gx, nomv(j,1), nomv(j,2), mrk{j}, 'MarkerSize', 10, 'MarkerFaceColor', col(j,:), ...
                           'MarkerEdgeColor', 'k', 'LineWidth', 1.2, 'LineStyle', 'none'); %#ok<AGROW>
        txt{end+1} = sprintf('Nominal %s', nom{j}); %#ok<AGROW>
    end
    if p == 1
        geolimits(gx, gran_la, gran_lo);
        title(gx, 'Zona d''impacte (golf de Cadis)');
    else
        geolimits(gx, lim_la, lim_lo);
        title(gx, 'Detall: caiguda de l''etapa 1 prop de la costa');
    end
    lg = legend(h, txt, 'NumColumns', 4);  lg.Layout.Tile = 'south';
    lg.Color = [0.12 0.15 0.20];  lg.TextColor = 'w';          % fons fosc: es veuen la traça blanca i la costa
    gx.LatitudeLabel.String = 'Latitud';  gx.LongitudeLabel.String = 'Longitud';
    if ~isempty(fitxer)
        [d_f, n_f, e_f] = fileparts(fitxer);
        if p == 2, n_f = [n_f '_detall']; end
        estil_figura(fig(p), 17.4, 15 - 3*(p == 2), fullfile(d_f, [n_f e_f]), struct('titols', 'cap'));
    end
end
end
