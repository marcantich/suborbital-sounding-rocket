function grafics_toveres(est, mis, dir_out) %#ok<INUSL>
% GRAFICS_TOVERES  Figures de l'estudi de toveres (estudi_toveres.m).
%   ACTIVA: fig_tov_seleccio (grafic_seleccio.m). La resta estan comentades:
%   fig_tov_adaptacio  relació d'àrees adaptada a cada altitud i trajectòria real
%   fig_tov_E1_temps, fig_tov_E2_temps  funcionament instant a instant
%   fig_tov_optim      escombrat en eps: impuls total, Delta v, massa i apogeu
%   fig_tov_pareto     rendiment / massa, con i campana
%   fig_tov_contorn    contorn de les toveres triades
if nargin < 3, dir_out = ''; end
if ~isempty(dir_out) && ~exist(dir_out, 'dir'), mkdir(dir_out); end
veh = est.veh;  T = est.tria;  ks = est.ct.k_sep;
nomE = {'Etapa 1 (sòlid)', 'Etapa 2 (líquid)'};
g = [veh.par.prop.gamma_n, veh.in.gamma];
cols = lines(4);

%% 0. Selecció d'eps amb els dos criteris
grafic_seleccio(est, dir_out);

% La resta de figures estan desactivades. Per recuperar-les, esborreu les línies %{ i %} d'aquest bloc.
%{
%% 1. Mapa d'adaptació
f = figure('Name', 'Toveres: adaptació', 'Color', 'w', 'Position', [80 80 1100 430]);
tl = tiledlayout(f, 1, 2, 'TileSpacing', 'compact');
for e = 1:2
    ax = nexttile(tl);  hold(ax, 'on');  grid(ax, 'on');  box(ax, 'on');
    H = est.hist{e};
    hh = linspace(0, 30e3, 200);  [~, pa] = atmosfera(hh);
    if e == 1
        Pcs = [min(H.Pc(H.util)), trapz(H.t, H.Pc)/H.t(end), max(H.Pc)];
    else
        Pcs = veh.in.Pc;
    end
    for k = 1:numel(Pcs)
        ee = eps_adaptada(g(e), pa/Pcs(k));
        plot(ax, hh/1e3, ee, 'Color', cols(k,:), 'LineWidth', 1.2, ...
             'DisplayName', sprintf('adaptada (p_e = p_a), P_c = %.2f MPa', Pcs(k)/1e6));
    end
    ee = eps_adaptada(g(e), ks*pa/Pcs(end));
    plot(ax, hh/1e3, ee, 'k--', 'DisplayName', sprintf('despreniment (p_e = %.1f p_a), P_c = %.2f MPa', ks, Pcs(end)/1e6));
    plot(ax, H.h(H.util)/1e3, H.eps_adapt(H.util), 'k', 'LineWidth', 2.2, 'DisplayName', 'adaptada al llarg del vol');
    yline(ax, T(e).eps, 'r', sprintf('\\epsilon triada = %.2f', T(e).eps), 'HandleVisibility', 'off', 'LineWidth', 1.5);
    xline(ax, [H.h(1) H.h(end)]/1e3, ':', {'encesa', 'apagada'}, 'HandleVisibility', 'off');
    set(ax, 'YScale', 'log');
    if e == 1, ylim(ax, [1.5 40]); else, ylim(ax, [2 300]); end
    xlabel(ax, 'h [km]');  ylabel(ax, '\epsilon = A_e/A_t');  title(ax, nomE{e});
    legend(ax, 'Location', 'southeast', 'FontSize', 8);
end
desa(f, dir_out, 'fig_tov_adaptacio');

%% 2. Instant a instant
for e = 1:2
    H = est.hist{e};
    f = figure('Name', sprintf('Toveres: etapa %d en el temps', e), 'Color', 'w', 'Position', [80 60 1000 750]);
    tl = tiledlayout(f, 3, 2, 'TileSpacing', 'compact');
    title(tl, sprintf('%s: %s, \\epsilon = %.2f', nomE{e}, T(e).perfil, T(e).eps));
    k = find(diff(sign(H.pe - H.pa)) ~= 0 & H.util(1:end-1));
    t_ad = H.t(k);
    ax = nexttile(tl);  plot(ax, H.t, H.Pc/1e6, 'LineWidth', 1.3);  ylabel(ax, 'P_c [MPa]');
    ax(2) = nexttile(tl);  plot(ax(2), H.t, H.h/1e3, 'LineWidth', 1.3);  ylabel(ax(2), 'h [km]');
    ax(3) = nexttile(tl);
    semilogy(ax(3), H.t, H.pa/1e3, H.t, H.pe/1e3, H.t, ks*H.pa/1e3, 'k--', 'LineWidth', 1.3);
    ylabel(ax(3), 'p [kPa]');  legend(ax(3), 'p_a', 'p_e', sprintf('%.1f p_a', ks), 'Location', 'best');
    ax(4) = nexttile(tl);
    plot(ax(4), H.t, H.F/1e3, H.t, H.F_adapt/1e3, '--', H.t, H.F_buit/1e3, ':', 'LineWidth', 1.3);
    ylabel(ax(4), 'F [kN]');  legend(ax(4), 'real', 'adaptada a cada instant', 'al buit', 'Location', 'best');
    ax(5) = nexttile(tl);  plot(ax(5), H.t, H.CF, 'LineWidth', 1.3);  ylabel(ax(5), 'C_F');
    ax(6) = nexttile(tl);  plot(ax(6), H.t, H.Isp, 'LineWidth', 1.3);  ylabel(ax(6), 'I_{sp} [s]');
    if e == 1                                             % la cua d'apagada distorsiona C_F i Isp
        v = H.t(H.util);  set(ax(5), 'YLim', [0.9*min(H.CF(H.util)) 1.05*max(H.CF(H.util))]);
        set(ax(6), 'YLim', [0.9*min(H.Isp(H.util)) 1.05*max(H.Isp(H.util))]);
        for j = 1:6, xline(ax(j), v(end), ':', 'HandleVisibility', 'off'); end
    end
    for j = 1:6
        grid(ax(j), 'on');  box(ax(j), 'on');  xlim(ax(j), [0 H.t(end)]);  xlabel(ax(j), 't [s]');
        for q = 1:numel(t_ad), xline(ax(j), t_ad(q), 'r-.', 'HandleVisibility', 'off'); end
    end
    desa(f, dir_out, sprintf('fig_tov_E%d_temps', e));
end

%% 3. Optimització
f = figure('Name', 'Toveres: optimització', 'Color', 'w', 'Position', [60 60 1300 600]);
tl = tiledlayout(f, 2, 4, 'TileSpacing', 'compact');
etq = {'It', 'Impuls total [kN s]', 1e-3; 'dv', '\Delta v propulsiu [m/s]', 1; 'm_tov', 'massa de la tovera [kg]', 1};
for e = 1:2
    r = est.R{e};
    for q = 1:3
        ax = nexttile(tl);  hold(ax, 'on');  grid(ax, 'on');  box(ax, 'on');
        for p = 1:2
            nom = {'conica', 'campana'};  s = r.(nom{p});
            y = s.(etq{q,1})*etq{q,3};  yok = y;  yok(~s.ok) = NaN;
            plot(ax, s.eps, y, ':', 'Color', cols(p,:), 'HandleVisibility', 'off');
            plot(ax, s.eps, yok, 'Color', cols(p,:), 'LineWidth', 1.8, 'DisplayName', nom{p});
        end
        s = r.(T(e).perfil);
        plot(ax, T(e).eps, s.(etq{q,1})(T(e).i)*etq{q,3}, 'rp', 'MarkerSize', 12, 'MarkerFaceColor', 'r', ...
             'DisplayName', 'triada');
        xline(ax, est.veh_ref_eps(e), '--', 'referència', 'HandleVisibility', 'off');
        xlabel(ax, '\epsilon');  ylabel(ax, etq{q,2});  title(ax, nomE{e});
        if q == 1, legend(ax, 'Location', 'best'); end
    end
    ax = nexttile(tl);  a = est.apogeu{e};
    plot(ax, a.eps, a.h/1e3, 'o-', 'LineWidth', 1.3);  grid(ax, 'on');  box(ax, 'on');  hold(ax, 'on');
    xline(ax, T(e).eps, 'r', 'triada');  xlabel(ax, '\epsilon');  ylabel(ax, 'apogeu [km]');
    title(ax, sprintf('%s (%s)', nomE{e}, T(e).perfil));
end
title(tl, 'Línia contínua: compleix les restriccions; puntejada: no les compleix');
desa(f, dir_out, 'fig_tov_optim');

%% 4. Rendiment / massa
f = figure('Name', 'Toveres: rendiment/massa', 'Color', 'w', 'Position', [80 80 1100 430]);
tl = tiledlayout(f, 1, 2, 'TileSpacing', 'compact');
for e = 1:2
    ax = nexttile(tl);  hold(ax, 'on');  grid(ax, 'on');  box(ax, 'on');
    r = est.R{e};
    for p = 1:2
        nom = {'conica', 'campana'};  s = r.(nom{p});
        y = s.It/1e3;  y(~s.ok) = NaN;
        plot(ax, s.m_tov, y, 'Color', cols(p,:), 'LineWidth', 1.8, 'DisplayName', nom{p});
        i = r.opt.(nom{p}).rm;
        if ~isnan(i)
            plot(ax, s.m_tov(i), s.It(i)/1e3, 'o', 'Color', cols(p,:), 'MarkerSize', 9, 'LineWidth', 1.5, ...
                 'DisplayName', sprintf('genoll %s: \\epsilon = %.2f', nom{p}, s.eps(i)));
        end
    end
    s = r.(T(e).perfil);
    plot(ax, s.m_tov(T(e).i), s.It(T(e).i)/1e3, 'rp', 'MarkerSize', 12, 'MarkerFaceColor', 'r', ...
         'DisplayName', sprintf('triada: \\epsilon = %.2f', T(e).eps));
    xlabel(ax, 'massa de la tovera [kg]');  ylabel(ax, 'impuls total [kN s]');  title(ax, nomE{e});
    legend(ax, 'Location', 'southeast');
end
desa(f, dir_out, 'fig_tov_pareto');

%% 5. Contorns
f = figure('Name', 'Toveres: contorns', 'Color', 'w', 'Position', [80 80 1100 420]);
tl = tiledlayout(f, 1, 2, 'TileSpacing', 'compact');
for e = 1:2
    ax = nexttile(tl);  hold(ax, 'on');  grid(ax, 'on');  box(ax, 'on');  axis(ax, 'equal');
    [x, r] = contorn_complet(veh, e);
    plot(ax, 1e3*x, 1e3*r, 'k', 1e3*x, -1e3*r, 'k', 'LineWidth', 1.8);
    nom = {'conica', 'campana'};
    alt = nom{~strcmp(nom, T(e).perfil)};
    if e == 1, tv = veh.par.tov;  Dt = veh.E1.Dt; else, tv = veh.in.tov;  Dt = veh.liq.Dt; end
    tv.perfil = alt;  tv.campana = est.ct.campana;
    c = contorn_tovera(Dt, T(e).eps, tv);
    plot(ax, 1e3*c.x, 1e3*c.r, '--', 'Color', cols(2,:));
    xline(ax, 0, ':', 'gola');
    xlabel(ax, 'x [mm]');  ylabel(ax, 'r [mm]');
    title(ax, sprintf('%s: %s, \\epsilon = %.2f (discontínua: %s)', nomE{e}, T(e).perfil, T(e).eps, alt));
end
desa(f, dir_out, 'fig_tov_contorn');
%}
end

function ee = eps_adaptada(g, pr)
% eps de la tovera adaptada per a un vector de relacions pa/Pc (NaN fora del règim supersònic)
prc = (2/(g+1))^(g/(g-1));
ee = nan(size(pr));
i = pr < prc & pr > 1e-6;
ee(i) = eps_de_pr(g, pr(i));
end

function [x, r] = contorn_complet(veh, e)
% Contorn convergent (con) + divergent de la tovera de l'etapa e
if e == 1
    tv = veh.par.tov;  Dt = veh.E1.Dt;  Dc = veh.mot.D_int;  th = tv.semiangle_conv;  ee = veh.E1.eps;
else
    tv = veh.in.tov;  Dt = veh.liq.Dt;  Dc = veh.liq.Dc;  th = veh.in.theta_conv;  ee = veh.in.eps;
end
c = contorn_tovera(Dt, ee, tv);
L_conv = (Dc - Dt)/2/tand(th);
x = [-L_conv; c.x];  r = [Dc/2; c.r];
end

function desa(f, dir_out, nom)
if ~isempty(dir_out)
    exportgraphics(f, fullfile(dir_out, [nom '.pdf']), 'ContentType', 'vector');
end
end
