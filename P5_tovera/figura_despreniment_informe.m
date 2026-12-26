function out = figura_despreniment_informe(dir_res, dir_out, fer_mc)
% FIGURA_DESPRENIMENT_INFORME  Figures i taula de l'informe per justificar que les toveres triades no es
% desprenen en cap moment de la combustió útil, a cap altitud, i per donar-ne les dimensions.
% NO canvia el disseny: només llegeix els resultats d'una execució de main_CPC.
%
%   dir_res : carpeta de resultats amb toveres.mat i resultats.mat (per defecte resultats/ultim)
%   dir_out : carpeta de sortida (per defecte resultats/figures_informe_toveres_<data>)
%   fer_mc  : true (defecte) = repeteix els vols del Monte Carlo (mateixos sortejos que montecarlo_vol, rng(1));
%             o bé l'struct out.mc d'una execució anterior (figura_despreniment.mat), per no repetir-lo
%
% Sortides:
%   fig_tov_despreniment.pdf  p_e/p_a contra l'altitud al llarg de la combustió de cada etapa: vol nominal,
%                             mínim de cada vol del Monte Carlo, zona de despreniment (Summerfield, criteri
%                             de disseny) i llindar de Stark (verificació)
%   fig_tov_contorns.pdf      contorn a escala de les dues toveres (convergent + divergent)
%   dimensions_toveres.md     taula de dimensions
aqui = fileparts(fileparts(mfilename('fullpath')));
if nargin < 1 || isempty(dir_res), dir_res = fullfile(aqui, 'resultats', 'ultim'); end
if nargin < 2 || isempty(dir_out)
    dir_out = fullfile(aqui, 'resultats', ['figures_informe_toveres_' char(datetime('now', 'Format', 'yyyyMMdd'))]);
end
if nargin < 3, fer_mc = true; end
if ~exist(dir_out, 'dir'), mkdir(dir_out); end
S = load(fullfile(dir_res, 'toveres.mat'));  est = S.toveres;
R = load(fullfile(dir_res, 'resultats.mat'), 'cf', 'mis');
veh = est.veh;  vol = est.vol;  T = est.tria;  ct = est.ct;  cf = R.cf;  mis = R.mis;
frac = [ct.E1.frac_Pc, 0.5];
g  = [veh.par.prop.gamma_n, veh.in.gamma];
ee = [veh.E1.eps, veh.in.eps];
Me = arrayfun(@(k) fzero(@(M) AR(g(k), M) - ee(k), [1 + 1e-9, 60]), 1:2);
lim_sum = ct.k_sep;                                   % criteri de disseny (Summerfield)
lim_stk = 1./Me;                                      % verificació (Stark 2005: p_sep/p_a = 1/M_sep; la variant pi/(3M) de la diap. 22 és antiga)

%% Vol nominal
for e = 1:2
    H = historia_tovera(veh, vol, e, frac(e));
    nomv(e) = struct('h', H.h(:), 'r', H.pe(:)./H.pa(:), 'u', H.util(:)); %#ok<AGROW>
end

%% Monte Carlo: mínim de p_e/p_a de cada vol (fase útil) i altitud on es dona
mc = struct('h', {[], []}, 'r', {[], []});
if isstruct(fer_mc)
    mc = fer_mc;  fer_mc = true;
elseif fer_mc
    s = cf.mc;  N = s.N;
    nom = simula_vol(veh, cf, mis);
    c = cf;  c.ajusta_elevacio = false;  c.elevacio = nom.elev;
    rng(1);
    for e = 1:2, mc(e).h = nan(N, 1);  mc(e).r = nan(N, 1); end
    fprintf('Monte Carlo (%d vols) per a p_e/p_a...\n', N);
    for k = 1:N
        p = struct('d_elev', s.sig_elev*randn, 'd_az', s.sig_az*randn, 'kI1', 1 + s.sig_I1*randn, ...
                   'kI2', 1 + s.sig_I2*randn, 'kCd', 1 + s.sig_Cd*randn, 'km', 1 + s.sig_m*randn);
        try
            v = simula_vol(veh, c, mis, p);
            for e = 1:2
                H = historia_tovera(veh, v, e, frac(e));
                r = H.pe(:)./H.pa(:);  r(~H.util) = Inf;
                [mc(e).r(k), i] = min(r);  mc(e).h(k) = H.h(i);
            end
        catch err
            fprintf('   vol %d: %s\n', k, err.message);
        end
    end
end

%% Figura 1: p_e/p_a contra l'altitud
cols = [0.00 0.45 0.74; 0.85 0.33 0.10];
nomE = {'Etapa 1 (sòlid)', 'Etapa 2 (líquid)'};
nomP = strrep(strrep({T.perfil}, 'conica', 'cònica'), 'campana', 'campana');
f = figure('Color', 'w', 'Visible', 'off');
tl = tiledlayout(f, 1, 2, 'TileSpacing', 'compact');
for e = 1:2
    ax = nexttile(tl);  hold(ax, 'on');  grid(ax, 'on');  box(ax, 'on');
    n = nomv(e);  hx = [0 ceil(max(n.h)/1e3/5)*5];
    patch(ax, [hx(1) hx(2) hx(2) hx(1)], [0.1 0.1 lim_sum lim_sum], [0.85 0.85 0.85], 'EdgeColor', 'none', ...
          'DisplayName', sprintf('despreniment (Summerfield, p_e < %.1f p_a)', lim_sum));
    yline(ax, lim_stk(e), 'k--', 'LineWidth', 1, ...
          'DisplayName', sprintf('llindar de Stark, 1/M_e = %.3f', lim_stk(e)));
    yline(ax, 1, ':', 'Color', [0.4 0.4 0.4], 'LineWidth', 0.75, 'DisplayName', 'tovera adaptada (p_e = p_a)');
    if any(~n.u)
        r = n.r;  r(n.u) = NaN;
        plot(ax, n.h/1e3, r, ':', 'Color', cols(e,:), 'LineWidth', 1, ...
             'DisplayName', 'encesa i cua d''apagada');
    end
    r = n.r;  r(~n.u) = NaN;
    plot(ax, n.h/1e3, r, '-', 'Color', cols(e,:), 'LineWidth', 1.5, 'DisplayName', 'vol nominal (combustió útil)');
    if fer_mc
        plot(ax, mc(e).h/1e3, mc(e).r, '.', 'Color', 0.6*cols(e,:), 'MarkerSize', 5, ...
             'DisplayName', sprintf('mínim de cada vol del Monte Carlo (%d)', sum(~isnan(mc(e).r))));
    end
    [rm, i] = min(n.r(n.u));  hu = n.h(n.u);
    plot(ax, hu(i)/1e3, rm, 'ko', 'MarkerSize', 6, 'LineWidth', 1, 'HandleVisibility', 'off');
    text(ax, hu(i)/1e3, rm, sprintf('  mín. %.2f (\\times%.2f)', rm, rm/lim_sum), 'FontSize', 8, ...
         'VerticalAlignment', 'top');
    set(ax, 'YScale', 'log');  ylim(ax, [0.2 100]);  xlim(ax, hx);
    xlabel(ax, 'h [km]');  ylabel(ax, 'p_e / p_a');
    title(ax, sprintf('%s: %s, \\epsilon = %.2f', nomE{e}, nomP{e}, T(e).eps));
    legend(ax, 'Location', 'northwest', 'FontSize', 7);
end
estil_figura(f, 17.4, 7.5, fullfile(dir_out, 'fig_tov_despreniment.pdf'));
close(f);

%% Dimensions
d1.Dt = veh.E1.Dt;  d1.At = veh.E1.At;  c1 = contorn_tovera(d1.Dt, veh.E1.eps, veh.par.tov);
d1.De = c1.De;  d1.Ae = pi*c1.De^2/4;  d1.L = c1.L_div;  d1.Dc = veh.mot.D_int;
d1.th_c = veh.par.tov.semiangle_conv;  d1.L_conv = (d1.Dc - d1.Dt)/2/tand(d1.th_c);
tv2 = veh.in.tov;  tv2.campana = ct.campana;
d2.Dt = veh.liq.Dt;  d2.At = veh.liq.At;  c2 = contorn_tovera(d2.Dt, veh.in.eps, tv2);
d2.De = c2.De;  d2.Ae = pi*c2.De^2/4;  d2.L = c2.L_div;  d2.Dc = veh.liq.Dc;
d2.th_c = veh.in.theta_conv;  d2.L_conv = veh.liq.L_conv;
L15 = (c2.De - d2.Dt)/2/tand(15);                     % con de 15 graus de referència de la campana
% Punts del contorn de Rao (Tema 7 diap. 15; Huzel & Huang): N = final de l'arc de gola de radi 0,382 Rt
% (pendent theta_n), E = sortida (pendent theta_e), Q = tall de les dues tangents (punt de control de la
% paràbola, Bézier quadràtica). Coordenades x des del pla de la gola, r des de l'eix (mateix càlcul que contorn_tovera.m).
Rt = d2.Dt/2;  Re = c2.De/2;  thn = c2.theta_n;  the = c2.theta_e;
xN = 0.382*Rt*sind(thn);  rN = Rt + 0.382*Rt*(1 - cosd(thn));
xE = c2.L_div;  rE = Re;
xQ = (rE - rN + tand(thn)*xN - tand(the)*xE)/(tand(thn) - tand(the));  rQ = rN + tand(thn)*(xQ - xN);
d2.N = [xN rN];  d2.E = [xE rE];  d2.Q = [xQ rQ];

fid = fopen(fullfile(dir_out, 'dimensions_toveres.md'), 'w', 'n', 'UTF-8');  w = @(varargin) fprintf(fid, varargin{:});
w('# Dimensions de les toveres (%s)\n\nGenerada per `figura_despreniment_informe.m` el %s a partir de `%s`.\n\n', ...
  char(datetime('now', 'Format', 'yyyy-MM-dd')), char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm')), dir_res);
w('| Magnitud | Etapa 1 (sòlid) | Etapa 2 (líquid) |\n|---|---|---|\n');
w('| Perfil del divergent | cònic, semiangle %.1f graus | campana %.0f %% (Rao parabòlica), theta_n = %.1f, theta_e = %.1f graus |\n', ...
  veh.par.tov.semiangle_div, 100*ct.campana.f_long, c2.theta_n, c2.theta_e);
w('| Relació d''àrees eps = Ae/At | %.2f | %.2f |\n', veh.E1.eps, veh.in.eps);
w('| Diàmetre de gola Dt [mm] | %.1f | %.1f |\n', 1e3*d1.Dt, 1e3*d2.Dt);
w('| Àrea de gola At [cm2] | %.2f | %.2f |\n', 1e4*d1.At, 1e4*d2.At);
w('| Diàmetre de sortida De [mm] | %.1f | %.1f |\n', 1e3*d1.De, 1e3*d2.De);
w('| Àrea de sortida Ae [cm2] | %.1f | %.1f |\n', 1e4*d1.Ae, 1e4*d2.Ae);
w('| Longitud del divergent [mm] | %.0f | %.0f (con de 15 graus equivalent: %.0f) |\n', 1e3*d1.L, 1e3*d2.L, 1e3*L15);
w('| Radi de l''arc de gola aigües avall [mm] | (no modelat: con recte des de la gola) | %.1f (0,382 Rt) |\n', 1e3*0.382*d2.Dt/2);
w('| Punt N (x_N, r_N) [mm], inici de la paràbola | — | (%.2f, %.2f) |\n', 1e3*d2.N);
w('| Punt E (x_E = L_n, r_E = R_e) [mm], sortida | (%.1f, %.1f) | (%.1f, %.2f) |\n', 1e3*d1.L, 1e3*d1.De/2, 1e3*d2.E);
w('| Punt Q (tall de tangents, control de la paràbola) [mm] | — | (%.2f, %.2f) |\n', 1e3*d2.Q);
w('| Diàmetre d''entrada al convergent [mm] | %.1f (interior del motor) | %.1f (cambra) |\n', 1e3*d1.Dc, 1e3*d2.Dc);
w('| Semiangle / longitud del convergent | %.0f graus / %.0f mm | %.0f graus / %.0f mm |\n', d1.th_c, 1e3*d1.L_conv, d2.th_c, 1e3*d2.L_conv);
w('| Mach de sortida M_e | %.3f | %.3f |\n', Me(1), Me(2));
w('| p_e/p_a mínima en combustió útil (nominal / Monte Carlo) | %.2f / %.2f | %.2f / %.2f |\n', ...
  min(nomv(1).r(nomv(1).u)), min(mc(1).r), min(nomv(2).r(nomv(2).u)), min(mc(2).r));
w('| Llindar Summerfield / Stark | %.2f / %.3f | %.2f / %.3f |\n', lim_sum, lim_stk(1), lim_sum, lim_stk(2));
fclose(fid);

%% Figura 2: contorns a escala
f = figure('Color', 'w', 'Visible', 'off');
tl = tiledlayout(f, 1, 2, 'TileSpacing', 'compact');
dd = {d1, d2};  cc = {c1, c2};
for e = 1:2
    ax = nexttile(tl);  hold(ax, 'on');  grid(ax, 'on');  box(ax, 'on');
    d = dd{e};  c = cc{e};
    x = [-d.L_conv; c.x];  r = [d.Dc/2; c.r];
    plot(ax, 1e3*x, 1e3*r, 'Color', cols(e,:), 'LineWidth', 1.5);
    plot(ax, 1e3*x, -1e3*r, 'Color', cols(e,:), 'LineWidth', 1.5);
    xline(ax, 0, ':', 'gola', 'HandleVisibility', 'off', 'FontSize', 7);
    if e == 2                                             % punts N, Q i E del contorn de Rao
        P3 = 1e3*[d.N; d.Q; d.E];
        plot(ax, P3([1 2 3],1), P3([1 2 3],2), 'k:', 'LineWidth', 0.75);
        plot(ax, P3(:,1), P3(:,2), 'ko', 'MarkerSize', 4, 'MarkerFaceColor', 'k');
        text(ax, P3(:,1), P3(:,2), {'  N', '  Q', '  E'}, 'FontSize', 8, 'VerticalAlignment', 'bottom');
    end
    axis(ax, 'equal');  xlabel(ax, 'x [mm]');  ylabel(ax, 'r [mm]');
    title(ax, sprintf('%s: %s, \\epsilon = %.2f', nomE{e}, nomP{e}, T(e).eps));
end
estil_figura(f, 17.4, 6, fullfile(dir_out, 'fig_tov_contorns.pdf'));
close(f);

out = struct('nominal', nomv, 'mc', mc, 'Me', Me, 'lim_stark', lim_stk, 'd1', d1, 'd2', d2);
save(fullfile(dir_out, 'figura_despreniment.mat'), 'out');
fprintf('Figures i taula a %s\n', dir_out);
type(fullfile(dir_out, 'dimensions_toveres.md'));
end

function a = AR(g, M)
a = 1./M.*((2/(g+1))*(1 + (g-1)/2*M.^2)).^((g+1)/(2*(g-1)));
end
