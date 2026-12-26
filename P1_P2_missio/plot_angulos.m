%% FIGURA: definicio dels angles alpha, gamma_bo, psi (pla vertical) i azimut chi (vista en planta)
% La geometria esta EXAGERADA (radi terrestre reduit i alpha limitada a 62 graus) perque psi real
% (~0.03 graus) es invisible i amb alpha ~ 85 graus els arcs se solapen; el titol porta els valors
% reals. alpha, gam, beta (= chi) [graus]; d [km]; out: carpeta (opcional).
function plot_angulos(alpha, gam, beta, d, out)
    psi = gam - alpha;                                  % angle central real a l'apagada
    a_real = alpha;  alpha = min(alpha, 62);            % alpha nomes per dibuixar
    cr = [.84 .15 .16];  cb = [.12 .31 .61];  cg = [.17 .63 .17];  cm = [.48 .17 .75];  ck = [.25 .25 .25];

    figure('Position',[40 40 1400 640], 'Color','w');
    tiledlayout(1,2, 'TileSpacing','compact', 'Padding','compact');

    %% Pla vertical (esquema)
    nexttile; hold on; box on; axis equal; axis off
    R = 0.35;  s = 1.0;                                 % radi de la Terra (exagerat) i longitud de la recta
    P  = [0 R];  Q = P + s*[cosd(alpha) sind(alpha)];   % pad i punt d'apagada
    ps = atan2d(Q(1), Q(2));                            % psi dibuixada (exagerada)
    th = linspace(60, 120, 200);
    plot(R*cosd(th), R*sind(th), 'Color',[.45 .3 .1], 'LineWidth',3);          % superficie
    text(.24, .20, 'Superfície terrestre', 'Color',[.45 .3 .1]);
    plot(0, 0, 'k+', 'MarkerSize',10);  text(.03, -.04, 'Centre de la Terra');

    plot([0 P(1)], [0 P(2)], ':', 'Color',ck, 'LineWidth',1.4);                % radi al pad (vertical del pad)
    plot([0 Q(1)], [0 Q(2)], ':', 'Color',ck, 'LineWidth',1.4);                % radi al coet (vertical local)
    plot([P(1) Q(1)], [P(2) Q(2)], '-', 'Color',cr, 'LineWidth',3.2);          % ascens recte
    plot([P(1)-.25 Q(1)+.15], [P(2) P(2)], '-', 'Color',cb, 'LineWidth',1.4);  % horitzontal del pad
    ex = [cosd(ps) -sind(ps)];                                                  % horitzontal local al coet
    plot(Q(1)+[-.15 .75]*ex(1), Q(2)+[-.15 .75]*ex(2), '-', 'Color',cg, 'LineWidth',2);
    plot(Q(1)+[0 .75], Q(2)*[1 1], '--', 'Color',cb, 'LineWidth',1.4);          % paral·lela a la del pad
    quiver(Q(1), Q(2), .7*cosd(alpha), .7*sind(alpha), 0, 'k', 'LineWidth',2.4, 'MaxHeadSize',.5);
    plot(P(1), P(2), 'o', 'MarkerFaceColor',cr, 'MarkerEdgeColor','k', 'MarkerSize',9);
    plot(Q(1), Q(2), 'o', 'MarkerFaceColor','y', 'MarkerEdgeColor','k', 'MarkerSize',9);

    % arcs d'angle
    arc(P, .30, 0, alpha, cr);                                                  % alpha al pad
    arc(Q, .36, 0, alpha, cr);                                                  % alpha al coet (respecte paral·lela)
    arc(Q, .52, -ps, alpha, cm);                                                % gamma al coet (respecte horitzontal local)
    arc(Q, .64, -ps, 0, cg);                                                    % psi al coet
    arc([0 0], .20, 90-ps, 90, cg);                                             % psi al centre

    text(P(1)+.33*cosd(alpha/2)+.03, P(2)+.33*sind(alpha/2), '\alpha', 'Color',cr, 'FontSize',15, 'FontWeight','bold');
    text(Q(1)+.40*cosd(alpha/2)+.02, Q(2)+.40*sind(alpha/2)-.03, '\alpha', 'Color',cr, 'FontSize',15, 'FontWeight','bold');
    text(Q(1)+.58*cosd((alpha-ps)/2)+.03, Q(2)+.58*sind((alpha-ps)/2)+.04, '\gamma_{bo}', 'Color',cm, 'FontSize',15, 'FontWeight','bold');
    text(Q(1)+.70, Q(2)-.035, '\psi', 'Color',cg, 'FontSize',15, 'FontWeight','bold');
    text(.04, .13, '\psi', 'Color',cg, 'FontSize',15, 'FontWeight','bold');

    text(-.58, P(2)+.045, 'Horitzontal del pad', 'Color',cb, 'HorizontalAlignment','left');
    text(Q(1)+.77, Q(2)+.02, 'paral·lela a la del pad', 'Color',cb, 'FontSize',9);
    text(Q(1)+.70*ex(1)+.04, Q(2)+.70*ex(2)-.07, 'Horitzontal local', 'Color',cg, 'FontWeight','bold');
    text(Q(1)+.70*cosd(alpha)-.10, Q(2)+.70*sind(alpha)-.06, '$\vec{v}_{bo}$', 'Interpreter','latex', 'FontSize',16, ...
         'HorizontalAlignment','right');
    text(P(1)-.04, P(2)-.14, 'Pad (El Arenosillo)', 'HorizontalAlignment','right', 'Color',cr, 'FontWeight','bold');
    text(Q(1)-.04, Q(2)-.05, sprintf('Apagada (h_{bo})'), 'HorizontalAlignment','right', 'FontWeight','bold');
    text(P(1)+.5*(Q(1)-P(1))+.03, P(2)+.5*(Q(2)-P(2))-.07, 'ascens recte', 'Color',cr, 'Rotation',alpha-90+90*0);

    xlim([-.6 2.1]);  ylim([-.12 2.2]);
    title({'Angles al pla vertical (esquema, escales exagerades)', ...
           sprintf('Valors reals: \\alpha = %.3f°   \\gamma_{bo} = \\alpha + \\psi = %.3f°   \\psi = %.3f°', a_real, gam, psi)}, 'FontSize',11);
    text(.85, 2.17, {'\alpha: respecte de l''horitzontal del pad (direcció fixa)', ...
                       '\gamma_{bo}: respecte de l''horitzontal local (perpendicular al radi)', ...
                       '\psi: angle central; l''horitzó local baixa \psi al llarg de la recta'}, ...
         'VerticalAlignment','top', 'FontSize',9.5, 'Color',ck);

    %% Vista en planta: azimut
    nexttile; hold on; box on; axis equal; axis off
    L = 1;  T = L*[sind(beta) cosd(beta)];
    quiver(0, 0, 0, .78*L, 0, 'Color',ck, 'LineWidth',2.2, 'MaxHeadSize',.35);
    text(0, .83*L, 'N', 'HorizontalAlignment','center', 'FontSize',14, 'FontWeight','bold', 'Color',ck);
    plot([0 .6*L], [0 0], '-', 'Color',[.7 .7 .7], 'LineWidth',1);  text(.63*L, 0, 'E', 'FontSize',12, 'Color',[.5 .5 .5]);
    plot([-.6*L 0], [0 0], '-', 'Color',[.7 .7 .7], 'LineWidth',1); text(-.66*L, 0, 'O', 'FontSize',12, 'Color',[.5 .5 .5]);
    plot([0 0], [-.6*L 0], '-', 'Color',[.7 .7 .7], 'LineWidth',1); text(0, -.65*L, 'S', 'HorizontalAlignment','center', 'FontSize',12, 'Color',[.5 .5 .5]);
    plot([0 T(1)], [0 T(2)], '-', 'Color',cr, 'LineWidth',3);
    tb = linspace(90, 90-beta, 200);                                            % arc de N cap a l'azimut (horari)
    plot(.45*L*cosd(tb), .45*L*sind(tb), 'Color',cm, 'LineWidth',2.6);
    tm = 90 - beta/2;
    text(.52*L*cosd(tm)*1.0, .52*L*sind(tm), '\chi', 'Color',cm, 'FontSize',17, 'FontWeight','bold');
    plot(0, 0, 'o', 'MarkerFaceColor',cr, 'MarkerEdgeColor','k', 'MarkerSize',10);
    plot(T(1), T(2), 'x', 'Color','m', 'MarkerSize',14, 'LineWidth',3);
    text(.03*L, -.07*L, 'Pad (El Arenosillo)', 'Color',cr, 'FontWeight','bold');
    text(T(1)+.04*L, T(2)-.04*L, sprintf('Objectiu (d = %.1f km)', d), 'Color','m', 'FontWeight','bold');
    xlim([-1.1 1.0]*L);  ylim([-1.1 1.0]*L);
    title({'Vista en planta: azimut de tir', sprintf('\\chi = %.2f°  (mesurat des del nord en sentit horari)', beta)}, 'FontSize',11);

    if nargin > 4 && ~isempty(out)
        if ~exist(out, 'dir'), mkdir(out); end
        estil_figura(gcf, 17.4, 8, fullfile(out, 'fig_angles.pdf'));
    end
end

%% Arc d'angle centrat a c, radi r, des de a1 fins a a2 [graus, respecte de l'eix x]
function arc(c, r, a1, a2, col)
    t = linspace(a1, a2, 60);
    plot(c(1) + r*cosd(t), c(2) + r*sind(t), 'Color',col, 'LineWidth',2.2);
end
