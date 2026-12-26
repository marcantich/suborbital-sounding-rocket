function grafic_seleccio(est, dir_out)
% GRAFIC_SELECCIO  Selecció de la relació d'àrees de les dues toveres amb els dos criteris
% (impuls total i Delta v), només amb el perfil triat a cada etapa. Figura fig_tov_seleccio.
%   Cada corba es normalitza amb el seu màxim factible per poder posar les dues etapes als mateixos eixos.
%   Línia contínua: compleix les restriccions; puntejada: no les compleix.
if nargin < 2, dir_out = ''; end
nomE = {'Etapa 1 (sòlid)', 'Etapa 2 (líquid)'};
crit = {'It', 'Impuls total / màxim [%]',    'Criteri 1: impuls total', 1e-3, 'kN s';
        'dv', '\Delta v / màxim [%]',        'Criteri 2: \Delta v',     1,    'm/s'};
cols = [0.00 0.45 0.74; 0.85 0.33 0.10];

f = figure('Name', 'Toveres: selecció', 'Color', 'w', 'Position', [80 80 1250 520]);
tl = tiledlayout(f, 1, 2, 'TileSpacing', 'compact');
for q = 1:2
    ax = nexttile(tl);  hold(ax, 'on');  grid(ax, 'on');  box(ax, 'on');
    for e = 1:2
        T = est.tria(e);  s = est.R{e}.(T.perfil);
        y = s.(crit{q,1});
        iopt = est.R{e}.opt.(T.perfil).(crit{q,1});       % màxim factible d'aquest criteri
        yn = 100*y/y(iopt);
        yok = yn;  yok(~s.ok) = NaN;
        c = cols(e,:);
        plot(ax, s.eps, yn, ':', 'Color', c, 'LineWidth', 1.2, 'HandleVisibility', 'off');
        plot(ax, s.eps, yok, 'Color', c, 'LineWidth', 2, ...
             'DisplayName', sprintf('%s, %s', nomE{e}, T.perfil));
        plot(ax, s.eps(iopt), 100, 'o', 'Color', c, 'MarkerSize', 10, 'LineWidth', 1.6, ...
             'DisplayName', sprintf('màxim: \\epsilon = %.2f (%.1f %s)', s.eps(iopt), y(iopt)*crit{q,4}, crit{q,5}));
        plot(ax, T.eps, yn(T.i), 'p', 'Color', c, 'MarkerFaceColor', c, 'MarkerSize', 14, ...
             'DisplayName', sprintf('triada: \\epsilon = %.2f (%.1f %s, %.2f %%)', T.eps, y(T.i)*crit{q,4}, ...
                                    crit{q,5}, yn(T.i)));
        xline(ax, T.eps, '--', 'Color', c, 'HandleVisibility', 'off');
    end
    set(ax, 'XScale', 'log', 'XTick', [2 3 4 5 6 8 10 15 20 25 30 40 60]);
    xlim(ax, [2 60]);  ylim(ax, [92 101]);
    xlabel(ax, '\epsilon = A_e/A_t');  ylabel(ax, crit{q,2});  title(ax, crit{q,3});
    legend(ax, 'Location', 'south', 'FontSize', 8);
end
title(tl, 'Línia contínua: compleix les restriccions; puntejada: no les compleix');
if ~isempty(dir_out)
    estil_figura(f, 17.4, 7.5, fullfile(dir_out, 'fig_tov_seleccio.pdf'));
end
end
