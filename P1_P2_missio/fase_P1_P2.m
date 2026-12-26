function mis = fase_P1_P2(cm, mostra)
% FASE_P1_P2  Enginyeria conceptual (P1: trajectòria i apuntat; P2: ascens i pressupost de Delta v).
% És l'antic script mission_requirements.m convertit en funció (mateixes equacions i funcions locals),
% amb totes les entrades a config_missio.m. Torna l'struct mis que fan servir les fases següents.
if nargin < 2, mostra = true; end
g0 = cm.g0;  Re = cm.Re;  mu = cm.mu;  Rair = cm.Rair;
h_ug = cm.h_ug;  h_bo = cm.h_bo;  m_fl = cm.m_fl;  m_asc = cm.m_asc;

%% 1. Llindar de microgravetat
a_D   = @(h) 0.5*rho_atm(h, g0, Rair)*cm.v_chk^2*cm.Cd*(pi*cm.D^2/4)/m_fl;
h_lim = fzero(@(h) a_D(h) - cm.a_res, [40e3 80e3]);

%% 2. Apogeu: Delta_h = g t^2/8
h_ap = h_ug;
for k = 1:5
    g_m  = mu/(Re + (h_ap+h_ug)/2)^2;
    dh   = g_m*cm.t_ug^2/8;
    h_ap = h_ug + dh;
end
h_apog = h_ug + dh*(1 + cm.marg_h);
g_m    = mu/(Re + (h_apog+h_ug)/2)^2;
t_mu   = 2*sqrt(2*(h_apog-h_ug)/g_m);

%% 2b. Apuntat
S = apuntat_balistic(cm.pad, cm.obj, h_bo, h_apog, mu, Re, cm.sig);

%% 3. Apagada i Delta v (punt de disseny)
CdA = cm.Cd*pi*cm.D^2/4;
[v_bo, t_b, a_b, dv_g, dv_D, dv_Dc, a_Dbo] = burn(h_bo, h_apog, S.alpha, m_asc, m_fl, CdA, mu, Re, g0, Rair);
dv_id = (v_bo + dv_g + dv_D)*(1 + cm.marg_dv);

mis.h_lim = h_lim;  mis.h_ug = h_ug;  mis.h_apog = h_apog;  mis.t_mu = t_mu;
mis.alpha = S.alpha;  mis.beta = S.beta;  mis.d = S.d;  mis.S = S;  mis.pad = cm.pad;  mis.obj = cm.obj;
mis.h_bo = h_bo;  mis.v_bo = v_bo;  mis.t_b = t_b;  mis.a_b = a_b;  mis.a_Dbo = a_Dbo;
mis.dv_g = dv_g;  mis.dv_D = dv_D;  mis.dv_Dc = dv_Dc;  mis.dv_ideal = dv_id;
mis.Re = Re;  mis.mu = mu;  mis.g0 = g0;  mis.cm = cm;

if mostra
    fprintf('\n=== P1-P2: enginyeria conceptual ===\n');
    fprintf('  h_lim (MIS-03) = %.1f km | h_ug = %.0f km | h_apog = %.2f km | t_ug = %.1f s\n', h_lim/1e3, h_ug/1e3, h_apog/1e3, t_mu);
    fprintf('  Apuntat: d = %.1f km, azimut = %.2f graus, elevació = %.2f graus\n', S.d/1e3, S.beta, S.alpha);
    fprintf('  Apagada (h_bo = %.0f km): v_bo = %.1f m/s, t_b = %.1f s, a_T = %.2f g0\n', h_bo/1e3, v_bo, t_b, a_b/g0);
    fprintf('  Delta v: grav+guiat %.1f | drag ascens %.1f | drag vol lliure %.1f | IDEAL = %.1f m/s\n', dv_g, dv_D, dv_Dc, dv_id);
end

%% 4-6. Figures (opcional): escombrat de h_bo, perfil de vol, angles i mapa d'impacte
if cm.figures
    out = cm.dir_figures;
    h_vec = (5:0.5:60)*1e3;
    [v_vec, ~, a_vec, g_vec, D_vec, Dc_vec, aD_vec] = burn(h_vec, h_apog, S.alpha, m_asc, m_fl, CdA, mu, Re, g0, Rair);
    dv_vec = (v_vec + g_vec + D_vec)*(1 + cm.marg_dv);
    ok = max(a_vec, aD_vec) <= 10*g0;
    plot_sweep(h_vec/1e3, v_vec, g_vec, D_vec, Dc_vec, dv_vec, a_vec/g0, aD_vec/g0, ok, h_bo/1e3, out)
    [r, v] = estat_burnout(h_bo, h_apog, S.alpha, mu, Re);
    V = 20/v(2)*v;  dt = 0.05;  R = zeros(2,2e4);  T = R(1,:);  a = -mu*r/norm(r)^3;
    for n = 1:2e4
        R(:,n) = r;  T(n) = (n-1)*dt;
        r = r + v*dt + a*dt^2/2;  a_new = -mu*r/norm(r)^3;  v = v + (a + a_new)*dt/2;  a = a_new;
        if norm(r) < Re, break, end
    end
    x = Re*atan2(R(1,1:n), R(2,1:n))/1e3;  z = (vecnorm(R(:,1:n)) - Re)/1e3;  T = T(1:n);
    plot_trajectory(x, z, T, V, h_ug/1e3, h_bo/1e3, out)
    plot_angulos(S.alpha, S.gam, S.beta, S.d/1e3, out)
    mis.seg = mapa_impacte(S, cm.d_seg, out);
end
end

%% COMBUSTIO A ACCELERACIO CONSTANT fins a h_bo (h_bo pot ser vector) — igual que mission_requirements.m
function [v_bo, t_b, a_b, dv_g, dv_D, dv_Dc, a_Dbo] = burn(h_bo, h_apog, alpha, m, m_c, CdA, mu, Re, g0, Rair)
    s    = sind(alpha);  c = cosd(alpha);
    [~, ~, v_vac] = estat_burnout(h_bo, h_apog, alpha, mu, Re);
    v_bo = v_vac;
    for k = 1:numel(h_bo)
        f = @(q) apogeu_drag(h_bo(k), alpha, q*v_vac(k), CdA, m_c, mu, Re, g0, Rair) - h_apog;
        if f(4) < 0, v_bo(k) = NaN; else, v_bo(k) = fzero(f, [1 4])*v_vac(k); end
    end
    dv_Dc = v_bo - v_vac;
    a_Dbo = 0.5*rho_atm(h_bo, g0, Rair).*v_bo.^2*CdA/m_c;
    [l_bo, ~] = geom_ascens(h_bo, alpha, Re);
    t_b  = 2*l_bo./v_bo;
    a_t  = v_bo.^2./(2*l_bo);
    g_m  = (mu/Re^2 + mu./(Re+h_bo).^2)/2;
    a_b  = hypot(a_t + g_m*s, g_m*c);
    dv_g = a_b.*t_b - v_bo;
    dv_D = zeros(size(h_bo));
    for k = 1:numel(h_bo)
        h = linspace(0, h_bo(k), 200);
        [lh, ~, ~, dlh] = geom_ascens(h, alpha, Re);
        dv_D(k) = trapz(h, rho_atm(h, g0, Rair).*v_bo(k).*sqrt(lh/l_bo(k)).*dlh)*CdA/(2*m);
    end
end

function h_ap = apogeu_drag(h_bo, alpha, v, CdA, m, mu, Re, g0, Rair)
    [~, z_bo, x_bo] = geom_ascens(h_bo, alpha, Re);
    y0 = [x_bo; Re + z_bo; v*cosd(alpha); v*sind(alpha)];
    f  = @(t, y) [y(3:4); -mu*y(1:2)/norm(y(1:2))^3 - 0.5*rho_atm(max(norm(y(1:2)) - Re, 0), g0, Rair)*norm(y(3:4))*y(3:4)*CdA/m];
    [~, Y] = ode45(f, [0 900], y0, odeset('RelTol',1e-8, 'Events',@(t, y) apogeu_ev(y)));
    h_ap = max(vecnorm(Y(:,1:2), 2, 2)) - Re;
end

function [val, term, dir] = apogeu_ev(y)
    val = dot(y(1:2), y(3:4));  term = 1;  dir = -1;
end

function plot_sweep(h, v, dg, dD, dDc, dv, ab, aD, ok, hd, out)
    [~, i] = min(dv./ok);  id = find(h >= hd, 1);  h0 = h(find(ok, 1));
    figure('Position',[60 60 1300 500], 'Color','w');  tiledlayout(1,2, 'TileSpacing','compact');
    nexttile; hold on; box on; grid on
    patch([h(1) h0 h0 h(1)], [0 0 4000 4000], [.85 .85 .85], 'EdgeColor','none', 'FaceAlpha',.6);
    plot(h, v, 'LineWidth',1.8);  plot(h, dg, 'LineWidth',1.8);  plot(h, dD, 'LineWidth',1.8);
    plot(h, dDc, 'LineWidth',1.8);  plot(h, dv, 'k', 'LineWidth',2.2);
    plot(h(i), dv(i), 'ko', 'MarkerFaceColor','y', 'MarkerSize',9);
    plot(h(id), dv(id), 'kp', 'MarkerFaceColor','r', 'MarkerSize',13);
    ylim([0 1.15*max(dv(ok))]);  xlabel('Altitud d''apagada h_{bo} [km]');  ylabel('Velocitat [m/s]');
    legend({'a_{max} > 10 g','v_{bo}','\Deltav_{grav+guiat}','\Deltav_{drag,ascens}','\Deltav_{drag,vol lliure}', ...
            '\Deltav_{ideal}','Mínim','Disseny'}, 'Location','northeast');
    nexttile; hold on; box on; grid on
    patch([h(1) h0 h0 h(1)], [0 0 30 30], [.85 .85 .85], 'EdgeColor','none', 'FaceAlpha',.6);
    plot(h, ab, 'LineWidth',1.8);  plot(h, aD, 'LineWidth',1.8);
    plot(h, max(ab, aD), 'k', 'LineWidth',2.2);  yline(10, 'r--', '10 g', 'LineWidth',1.5);
    plot(h(id), max(ab(id), aD(id)), 'kp', 'MarkerFaceColor','r', 'MarkerSize',13);
    ylim([0 25]);  xlabel('Altitud d''apagada h_{bo} [km]');  ylabel('Acceleració [g_0]');
    legend({'a_{max} > 10 g','a_T (combustió)','a_{D,bo} (arrossegament a l''apagada)','a_{max}','','Disseny'}, 'Location','northeast');
    if ~isempty(out), if ~exist(out,'dir'), mkdir(out); end, estil_figura(gcf, 17.4, 7.5, fullfile(out, 'fig_escombrat_hbo.pdf')); end
end

function plot_trajectory(x, z, T, V, hu, hbo, out)
    in = find(z >= hu, 1);  fin = find(z >= hu, 1, 'last');  [zap, iap] = max(z);
    P0 = [x(1); z(1)];  cp = [.84 .15 .16];  cb = [.12 .31 .61];  cg = [.17 .63 .17];  cm = [.48 .17 .75];
    figure('Position',[50 50 1400 620],'Color','w');  tiledlayout(1,2,'TileSpacing','compact');
    nexttile; hold on; box on; grid on
    fill([x(in:fin) fliplr(x(in:fin))], [z(in:fin) hu*ones(1,fin-in+1)], cg, 'FaceAlpha',.35, 'EdgeColor','none');
    plot([0 P0(1)], [0 P0(2)], 'Color',cp, 'LineWidth',2.8);
    plot(x(1:fin), z(1:fin), 'Color',cb, 'LineWidth',2.4);  plot(x(fin:end), z(fin:end), '--', 'Color',cb, 'LineWidth',1.8);
    yline(hu, '--', 'Color',cp);
    plot(P0(1), P0(2), 'o', 'MarkerFaceColor',cp, 'MarkerEdgeColor','k', 'MarkerSize',8);
    plot(x(iap), zap, 'p', 'MarkerFaceColor',[1 .84 0], 'MarkerEdgeColor','k', 'MarkerSize',16);
    quiver(P0(1), P0(2), V(1), V(2), 0, 'k', 'LineWidth',2, 'MaxHeadSize',.4);
    quiver(P0(1), P0(2), 0, V(2), 0, 'Color',cm, 'LineWidth',2, 'MaxHeadSize',.4);
    quiver(P0(1), P0(2), V(1), 0, 0, 'Color',cm, 'LineWidth',2, 'MaxHeadSize',.4);
    text(max(x), hu+1, sprintf('h_{\\mug} = %.0f km', hu), 'Color',cp, 'HorizontalAlignment','right');
    text(x(iap), zap+3, sprintf('h_{apog} = %.1f km', zap), 'HorizontalAlignment','center');
    text(P0(1)+1, P0(2)-3, sprintf('Apagada (h_{bo} = %.0f km)', hbo));
    xlim([-3 max(x)+3]);  ylim([-2 zap+12]);
    xlabel('Distància horitzontal x [km]');  ylabel('Altitud h [km]');  title('Perfil de vol suborbital');
    legend({'Microgravetat','Fase propulsada','Vol balístic'}, 'Location','south');
    nexttile; hold on; box on; grid on
    fill([x(in:fin) fliplr(x(in:fin))], [z(in:fin) hu*ones(1,fin-in+1)], cg, 'FaceAlpha',.35, 'EdgeColor','none');
    plot(x, z, 'Color',cb, 'LineWidth',2.4);  yline(hu, '--', 'Color',cp);  yline(zap, ':', 'Color',cb);
    plot(x(iap), zap, 'p', 'MarkerFaceColor',[1 .84 0], 'MarkerEdgeColor','k', 'MarkerSize',16);
    text(x(iap), hu+.35*(zap-hu), sprintf('t_{\\mug} = %.1f s', T(fin)-T(in)), 'FontWeight','bold', 'HorizontalAlignment','center');
    pad = .27*(x(fin)-x(in));  xlim([x(in)-pad, x(fin)+pad]);  ylim([hu-2, zap+2]);
    xlabel('Distància horitzontal x [km]');  ylabel('Altitud h [km]');  title('Finestra de microgravetat');
    if ~isempty(out), if ~exist(out,'dir'), mkdir(out); end, estil_figura(gcf, 17.4, 8, fullfile(out, 'fig_perfil_vol.pdf')); end
end
