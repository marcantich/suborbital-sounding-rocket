%% COMPARATIVA: TRAJECTÒRIA EL·LÍPTICA VS PARABÒLICA
clear; clc; close all;

% Paràmetres físics
g0 = 9.80665;          % m/s^2 (Nivell del mar)
Re = 6371e3;           % m (Radi terrestre)
mu = 3.986004418e14;   % m^3/s^2 (Paràmetre gravitacional)

% Condicions a l'apagada (Burnout)
h_bo = 35e3;           % Altitud d'apagada [m]
h_ap_target = 85e3;    % Altitud d'apogeu objectiu [m]
alpha_deg = 80;        % Angle d'elevació a l'apagada [graus]

% Velocitats inicials a burnout (calculades per energia kepleriana)
alpha_rad = deg2rad(alpha_deg);
vz_bo = sqrt(2 * mu * (1/(Re + h_bo) - 1/(Re + h_ap_target)));
v_bo  = vz_bo / sin(alpha_rad);
vx_bo = v_bo * cos(alpha_rad);

dt = 0.05; % Pas de temps [s]

%% 1. TRAJECTÒRIA EL·LÍPTICA (Gravetat central Kepleriana)
r_ell = [0; Re + h_bo];
v_ell = [vx_bo; vz_bo];
t_ell = 0;

R_ell = r_ell;
T_ell = t_ell;
a_ell = -mu * r_ell / norm(r_ell)^3;

while norm(r_ell) >= Re
    r_ell = r_ell + v_ell*dt + 0.5*a_ell*dt^2;
    a_new = -mu * r_ell / norm(r_ell)^3;
    v_ell = v_ell + 0.5*(a_ell + a_new)*dt;
    a_ell = a_new;
    t_ell = t_ell + dt;

    R_ell = [R_ell, r_ell]; %#ok<AGROW>
    T_ell = [T_ell, t_ell]; %#ok<AGROW>
end

theta = atan2(R_ell(1,:), R_ell(2,:));
x_ell = Re * theta / 1e3;                     % Abast sobre curvatura [km]
z_ell = (sqrt(sum(R_ell.^2, 1)) - Re) / 1e3;   % Altitud [km]

%% 2. TRAJECTÒRIA PARABÒLICA (Terra plana i g0 constant)
r_par = [0; h_bo];
v_par = [vx_bo; vz_bo];
t_par = 0;

R_par = r_par;
T_par = t_par;
a_par = [0; -g0];

while r_par(2) >= 0
    r_par = r_par + v_par*dt + 0.5*a_par*dt^2;
    v_par = v_par + a_par*dt;
    t_par = t_par + dt;

    R_par = [R_par, r_par]; %#ok<AGROW>
    T_par = [T_par, t_par]; %#ok<AGROW>
end

x_par = R_par(1,:) / 1e3; % Abast horitzontal [km]
z_par = R_par(2,:) / 1e3; % Altitud [km]

%% 3. PLOT COMPARATIU
figure('Color', 'w', 'Position', [100 100 1100 450]);
tiledlayout(1, 2, 'TileSpacing', 'compact');

% Subplot 1: Trajectòries
nexttile; hold on; box on; grid on;
plot(x_ell, z_ell, 'b-', 'LineWidth', 2, 'DisplayName', 'El·líptica (Central)');
plot(x_par, z_par, 'r--', 'LineWidth', 1.8, 'DisplayName', 'Parabòlica (Flat, g_0)');
yline(h_ap_target/1e3, 'k:', 'DisplayName', 'Objectiu 85 km');
xlabel('Abast Horitzontal x [km]');
ylabel('Altitud z [km]');
title('Perfil de vol balístic');
legend('Location', 'south');

% Subplot 2: Error vertical acumulat en el temps
nexttile; hold on; box on; grid on;
t_com = 0:dt:min(T_ell(end), T_par(end));
z_ell_i = interp1(T_ell, z_ell, t_com);
z_par_i = interp1(T_par, z_par, t_com);
err_z = (z_par_i - z_ell_i) * 1e3; % Error en metres

plot(t_com, err_z, 'm-', 'LineWidth', 2);
xlabel('Temps des del Burnout [s]');
ylabel('Error d''altitud z_{parab} - z_{el·lip} [m]');
title('Diferència d''altitud temporal');