%% Profile Plotter - US Standard Atmosphere 1976 (High Quality)
clear; clc; close all;

% Dades d'entrada
h = linspace(0, 100*1000, 1000); % Altitud geomètrica [m]
g0 = 9.80665;                    % Gravetat a nivell del mar [m/s^2]
Rair = 287.05287;                % Constant de l'aire sec [J/(kg*K)]

% Càlcul de propietats
[rho, T, P] = compute_atmosphere(h, g0, Rair);
h_km = h / 1000;                 % Altitud [km]

%% Configuració Estètica Global
set(0, 'DefaultTextInterpreter', 'latex');
set(0, 'DefaultLegendInterpreter', 'latex');
set(0, 'DefaultAxesTickLabelInterpreter', 'latex');
set(0, 'DefaultAxesFontName', 'Times New Roman');
set(0, 'DefaultAxesFontSize', 11);

% Colors professionals (Hex / RGB)
c_rho = [0.00, 0.45, 0.74]; % Blau profund
c_T   = [0.85, 0.33, 0.10]; % Vermell teula
c_P   = [0.15, 0.15, 0.15]; % Antracita / Negre

%% Creació de la Figura
fig = figure('Units', 'centimeters', 'Position', [2, 2, 24, 12], 'Color', 'w');

% Utilitzem tiledlayout per a un control precís de l'espaiat
t = tiledlayout(1, 3, 'TileSpacing', 'compact', 'Padding', 'compact');
title(t, '\textbf{Perfils Termodin\`amics --- ISA (0--80 km) + US76 (80--100 km)}', ...
    'FontSize', 13, 'Interpreter', 'latex');

% 1. Subplot Densitat
ax1 = nexttile;
semilogx(rho, h_km, 'Color', c_rho, 'LineWidth', 1.8);
grid(ax1, 'on'); set(ax1, 'GridLineStyle', ':', 'GridAlpha', 0.6);
xlabel('Densitat, $\rho$ \hspace{1mm} $[\mathrm{kg/m^3}]$');
ylabel('Altitud geom\`etrica, $h$ \hspace{1mm} $[\mathrm{km}]$');
title('Densitat');
ylim([0, 100]); xlim([1e-7, 2]);

% 2. Subplot Temperatura
ax2 = nexttile;
plot(T, h_km, 'Color', c_T, 'LineWidth', 1.8);
grid(ax2, 'on'); set(ax2, 'GridLineStyle', ':', 'GridAlpha', 0.6);
xlabel('Temperatura, $T$ \hspace{1mm} $[\mathrm{K}]$');
title('Temperatura');
ylim([0, 100]); xlim([160, 300]);
yticklabels(ax2, {}); % Ocultem eix Y per evitar duplicitat visual

% 3. Subplot Pressió
ax3 = nexttile;
semilogx(P, h_km, 'Color', c_P, 'LineWidth', 1.8);
grid(ax3, 'on'); set(ax3, 'GridLineStyle', ':', 'GridAlpha', 0.6);
xlabel('Pressio, $P$ \hspace{1mm} $[\mathrm{Pa}]$');
title('Pressio');
ylim([0, 100]); xlim([1e-2, 1e5]);
yticklabels(ax3, {});

%% Exportació d'alta qualitat (PDF vectorial i PNG 600 dpi)
exportgraphics(fig, 'Perfil_Atmosferic_US76.pdf', 'ContentType', 'vector');
exportgraphics(fig, 'Perfil_Atmosferic_US76.png', 'Resolution', 600);

%% Funció de càlcul atmosfèric
function [rho, T, P] = compute_atmosphere(h, g0, Rair)
r0 = 6356766;             % Radi efectiu terrestres [m]
H = r0 * h ./ (r0 + h);   % Altitud geopotencial [m]

% Matriu de capes: [H_base (m), T_base (K), gradient L (K/m), P_base (Pa)]
% ISA (ISO 2533) fins a H = 80 km; US76 per sobre
L = [0,       288.15, -0.0065,   101325.0; ...
    11000,   216.65,  0.0,       22632.06; ...
    20000,   216.65,  0.0010,     5474.889; ...
    32000,   228.65,  0.0028,      868.0187; ...
    47000,   270.65,  0.0,         110.9063; ...
    51000,   270.65, -0.0028,       66.93887; ...
    71000,   214.65, -0.0020,        3.956420; ...
    80000,   196.65, -0.0020,        0.886280; ...
    84852,   186.87,  0.0,           0.3733836; ...
    89716,   186.87,  0.00094,       0.15381];

rho = zeros(size(h)); T = zeros(size(h)); P = zeros(size(h));

for n = 1:numel(H)
    idx = find(L(:,1) <= H(n), 1, 'last');
    if isempty(idx), idx = 1; end
    b = L(idx, :);
    dH = H(n) - b(1);

    if b(3) == 0
        T(n) = b(2);
        P(n) = b(4) * exp(-g0 * dH / (Rair * T(n)));
    else
        T(n) = b(2) + b(3) * dH;
        P(n) = b(4) * (T(n) / b(2))^(-g0 / (b(3) * Rair));
    end
    rho(n) = P(n) / (Rair * T(n));
end
end
