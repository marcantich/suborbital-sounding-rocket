function res = valida_simulador(veh, cf, mis)
% VALIDA_SIMULADOR  Comprova simula_vol.m contra els models ja validats del projecte.
%   1. Vol al buit amb l'ascens de P1-P2 (recta a alpha, acceleració tangencial constant fins a h_bo) ->
%      ha d'arribar a l'apogeu requerit h_apog (estat_burnout + Kepler de P1).
%   2. Conservació de l'energia mecànica a la fase balística al buit.
%   3. Tram de l'etapa 1 amb C_D constant comparat amb ascens_etapa1.m (model del dimensionament del
%      motor): mateixa altitud i velocitat a l'apagada, llevat del cost del guiat que aquí s'inclou.
cm = mis.cm;  Re = mis.Re;  mu = mis.mu;  al = mis.alpha;

%% 1-2. Ascens de P1 al buit
[l_bo, ~] = geom_ascens(mis.h_bo, al, Re);
[~, ~, v_vac] = estat_burnout(mis.h_bo, mis.h_apog, al, mu, Re);
a_t = v_vac^2/(2*l_bo);  t_b = v_vac/a_t;
m   = 100;                                         % massa constant (sense consum): només importa F/m
g_m = (mu/Re^2 + mu/(Re + mis.h_bo)^2)/2;
F   = m*hypot(a_t + g_m*sind(al), g_m*cosd(al));   % empenyiment de P2 (a_T), amb el guiat
v = veh;
v.E1 = struct('D', 0.35, 'A', pi*0.35^2/4, 't', [0; t_b], 'Pc', [1; 1], 'mdot', [0; 0], 'At', 1, 'eps', 2, ...
              'Ae', 1, 'mp', 0, 'm_exp', 0, 'm_res', 0, 'ms', 0, 'L', 1, 'F_fun', @(t) F*(t <= t_b));
v.E2 = struct('D', 0.35, 'A', pi*0.35^2/4, 'F_vac', 0, 'mdot', 0, 'tb', 1e-3, 'Isp', 1, 'Ae', 0, 'pe', 0, ...
              'mp', 0, 'ms', 0, 'L', 1);
v.m_fl = m;
c = cf;  c.guiat = 'recta';  c.elevacio = al;  c.apagada_E2 = 'esgotament';  c.t_sep1 = 1e-3;  c.t_coast = 1e-3;
vol = simula_vol(v, c, mis, struct('sense_aire', true));
res.h_bo  = vol.bo1.h;   res.V_bo = vol.bo1.V;   res.apogeu = vol.apogeu;
fprintf('\n=== Validació del simulador ===\n');
fprintf(' 1. P1 al buit: h_bo = %.2f km (P1: %.2f) | v_bo = %.1f m/s (P1 al buit: %.1f) | apogeu = %.2f km (P1: %.2f)\n', ...
        res.h_bo/1e3, mis.h_bo/1e3, res.V_bo, v_vac, res.apogeu/1e3, mis.h_apog/1e3);
c2 = vol.cami;  ic = strcmp(c2.fase, 'Càpsula (pujada)') | strcmp(c2.fase, 'Càpsula (baixada)');
r = hypot(c2.y(ic,1), c2.y(ic,2));  E = c2.V(ic).^2/2 - mu./r;
res.err_E = max(abs(E - E(1)))/abs(E(1));
fprintf(' 2. Energia al vol balístic al buit: variació relativa màxima %.2e\n', res.err_E);

%% 3. Etapa 1 contra ascens_etapa1 (Cd constant de H-02, àrea de l'etapa 1)
c = cf;  c.cd_model = 'constant';  c.Cd_const = veh.par.tray.Cd;  c.guiat = 'recta';  c.elevacio = veh.par.tray.elev;
vol = simula_vol(veh, c, mis);
s = veh.sim_E1;
res.E1 = [vol.bo1.h s.h_bo; vol.bo1.V s.v_bo];
fprintf(' 3. Etapa 1 (C_D = %.1f): h = %.2f km (ascens_etapa1: %.2f) | v = %.1f m/s (%.1f)\n', ...
        c.Cd_const, vol.bo1.h/1e3, s.h_bo/1e3, vol.bo1.V, s.v_bo);
fprintf('    (diferència esperada: aquí el guiat resta empenyiment axial per compensar g cos(alpha); ascens_etapa1 no ho fa)\n');
end
