%% ZONA D'IMPACTE: comprova sobre la linia de costa que l'impacte (nominal i Monte Carlo) cau al mar
% a mes de d_seg [km] de la costa, i dibuixa el mapa. Linia de costa: Natural Earth 1:10M
% (es descarrega la primera vegada a Codes/dades/costa_golf_cadis.mat). out: carpeta on es desa el
% mapa (opcional).
function seg = mapa_impacte(S, d_seg, out)
    C = carrega_costa();
    terra = @(lat, lon) isinterior(C.terra, lon(:), lat(:));

    % Criteris de seguretat
    mc_mar = ~terra(S.mc.lat, S.mc.lon);
    d_mc   = arrayfun(@(la, lo) dist_costa(la, lo, C), S.mc.lat, S.mc.lon);
    s_tr   = [0 S.traj.s];                                       % traça a terra des de la plataforma
    s_q    = linspace(0, s_tr(end), 5000);
    sobre  = terra(interp1(s_tr, [S.pad(1) S.traj.lat], s_q), interp1(s_tr, [S.pad(2) S.traj.lon], s_q));
    seg.mar_nom   = ~terra(S.imp(1), S.imp(2));
    seg.d_nom     = dist_costa(S.imp(1), S.imp(2), C);
    seg.frac_mar  = mean(mc_mar);
    seg.d_min_mc  = min(d_mc(mc_mar));
    seg.km_terra  = mean(sobre)*s_tr(end)/1e3;                    % km de traça (ascens + balistic) sobre terra
    seg.ok        = seg.mar_nom && seg.frac_mar == 1 && seg.d_min_mc >= d_seg && seg.km_terra == 0;   % criteris (i)-(iii)

    fprintf('IMPACTE: (%.4f, %.4f) | al mar: %d | d_costa = %.1f km\n', S.imp, seg.mar_nom, seg.d_nom)
    fprintf('Monte Carlo (%d punts): %.1f %% al mar | d_costa min = %.1f km (requisit %.0f km) | sobrevol terra = %.1f km\n', ...
            numel(S.mc.lat), 100*seg.frac_mar, seg.d_min_mc, d_seg, seg.km_terra)
    if seg.ok, fprintf('>> REQUISIT DE SEGURETAT COMPLERT\n')
    else,      fprintf(2, '>> REQUISIT DE SEGURETAT NO COMPLERT: canvia el punt objectiu\n'); end

    % El·lipse 3-sigma de la dispersio (marc local est-nord [km])
    k  = pi*6371/180;
    EN = [(S.mc.lon - S.imp(2))*cosd(S.imp(1))*k, (S.mc.lat - S.imp(1))*k];
    [V, D] = eig(cov(EN));  th = linspace(0, 2*pi, 100);
    el = mean(EN)' + 3*V*sqrt(D)*[cos(th); sin(th)];
    el_lat = S.imp(1) + el(2,:)/k;  el_lon = S.imp(2) + el(1,:)/(k*cosd(S.imp(1)));

    % Mapa
    figure('Color','w', 'Position',[80 60 1000 780]);
    gx = geoaxes;  hold(gx, 'on');
    geobasemap(gx, 'satellite');
    geoplot(gx, C.costa(:,2), C.costa(:,1), 'y-', 'LineWidth',1);
    geoscatter(gx, S.mc.lat(mc_mar), S.mc.lon(mc_mar), 6, [.3 .8 1], 'filled', 'MarkerFaceAlpha',.4);
    geoscatter(gx, S.mc.lat(~mc_mar), S.mc.lon(~mc_mar), 10, 'r', 'filled');
    geoplot(gx, el_lat, el_lon, 'c-', 'LineWidth',1.5);
    geoplot(gx, [S.pad(1) S.traj.lat], [S.pad(2) S.traj.lon], 'w-', 'LineWidth',2);
    geoplot(gx, S.pad(1), S.pad(2), '^', 'MarkerSize',10, 'MarkerFaceColor','r', 'MarkerEdgeColor','k');
    geoplot(gx, S.obj(1), S.obj(2), 'x', 'MarkerSize',14, 'LineWidth',2.5, 'Color','m');
    geoplot(gx, S.imp(1), S.imp(2), 'o', 'MarkerSize',9, 'MarkerFaceColor','w', 'MarkerEdgeColor','k');
    la = [S.pad(1); S.mc.lat];  lo = [S.pad(2); S.mc.lon];  m = 0.15;
    geolimits(gx, [min(la)-m max(la)+m], [min(lo)-m max(lo)+m]);
    legend(gx, {'Costa (NE 1:10M)','Dispersió MC (mar)','Dispersió MC (terra)','El·lipse 3\sigma', ...
                'Traça a terra','El Arenosillo','Objectiu','Impacte (Kepler)'}, ...
           'Location','northeast');
    title(gx, sprintf('\\alpha = %.2f°  \\chi = %.2f°  |  abast = %.1f km  |  t_{bal} = %.0f s  |  d_{costa,min} = %.1f km', ...
                      S.alpha, S.beta, S.d/1e3, S.tof, seg.d_min_mc));

    if nargin > 2 && ~isempty(out)
        if ~exist(out, 'dir'), mkdir(out); end
        estil_figura(gcf, 13, 11, fullfile(out, 'fig_mapa_impacte.png'));
    end
end

%% Distancia minima [km] d'un punt a la costa (projeccio local; costa densificada a ~200 m)
function d = dist_costa(lat, lon, C)
    d = min(hypot((C.costa(:,1) - lon)*cosd(lat), C.costa(:,2) - lat))*pi*6371/180;
end

function C = carrega_costa()
    f = fullfile(fileparts(mfilename('fullpath')), 'dades', 'costa_golf_cadis.mat');
    if ~isfile(f), descarrega_costa(f); end
    C = load(f);
end

%% Descarrega Natural Earth (terra 1:10M, GeoJSON), retalla la caixa del Golf de Cadis i desa
function descarrega_costa(f)
    url   = 'https://raw.githubusercontent.com/nvkelso/natural-earth-vector/master/geojson/ne_10m_land.geojson';
    caixa = [-10 -4 35 39];                                     % [lon_min lon_max lat_min lat_max]
    fprintf('Descarregant la linia de costa (Natural Earth 1:10M, ~10 MB)...\n')
    tmp = [tempname '.geojson'];
    websave(tmp, url, weboptions('Timeout', 180));
    G = jsondecode(fileread(tmp));  delete(tmp)
    F = G.features;  if ~iscell(F), F = num2cell(F); end

    % Anells exteriors de cada poligon que toquen la caixa
    anells = {};
    for k = 1:numel(F)
        c = F{k}.geometry.coordinates;
        if strcmp(F{k}.geometry.type, 'Polygon'), pols = {c};
        elseif iscell(c),                          pols = c;
        else, pols = arrayfun(@(i) reshape(c(i,:,:,:), [size(c,2:3) 2]), 1:size(c,1), 'UniformOutput', false);
        end
        for j = 1:numel(pols)
            a = anell_ext(pols{j});
            if max(a(:,1)) >= caixa(1) && min(a(:,1)) <= caixa(2) && max(a(:,2)) >= caixa(3) && min(a(:,2)) <= caixa(4)
                anells{end+1} = a; %#ok<AGROW>
            end
        end
    end

    rect  = polyshape(caixa([1 2 2 1]), caixa([3 3 4 4]));
    terra = polyshape();
    for k = 1:numel(anells)
        terra = union(terra, intersect(polyshape(anells{k}(:,1), anells{k}(:,2)), rect));
    end

    % Linia de costa: contorn sense les vores artificials de la caixa, densificada a ~0.002 graus
    [x, y] = boundary(terra);
    vora = abs(x - caixa(1)) < 1e-9 | abs(x - caixa(2)) < 1e-9 | abs(y - caixa(3)) < 1e-9 | abs(y - caixa(4)) < 1e-9;
    x(vora) = NaN;  y(vora) = NaN;
    costa = densifica([x y], 0.002);
    if ~isfolder(fileparts(f)), mkdir(fileparts(f)); end
    font = url;
    save(f, 'terra', 'costa', 'caixa', 'font');
    fprintf('Costa desada a %s\n', f)
end

%% Primer anell (exterior) d'un poligon GeoJSON descodificat per jsondecode
function a = anell_ext(c)
    if iscell(c),                          a = c{1};
    elseif ismatrix(c) && size(c,2) == 2, a = c;
    else,                                  a = reshape(c(1,:,:), [], 2);
    end
end

function c = densifica(c, ds)
    out = cell(size(c,1), 1);
    for k = 1:size(c,1)-1
        if any(isnan([c(k,:) c(k+1,:)])), out{k} = c(k,:); continue, end
        n = max(1, ceil(norm(c(k+1,:) - c(k,:))/ds));
        out{k} = c(k,:) + (0:n-1)'/n.*(c(k+1,:) - c(k,:));
    end
    out{end} = c(end,:);
    c = vertcat(out{:});
end
