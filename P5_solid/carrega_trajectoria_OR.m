function pa_fun = carrega_trajectoria_OR(fitxer, t_encesa)
% CARREGA_TRAJECTORIA_OR  Pressió ambient al llarg de l'ascens a partir d'una exportació d'OpenRocket.
%
% A OpenRocket: Simulació -> Export data -> CSV, amb les columnes "Time" i "Altitude" en aquest ordre
% com a primeres columnes (unitats SI). Les línies que comencen per '#' s'ignoren.
%   t_encesa : instant d'encesa del motor dins de la simulació d'OpenRocket [s] (per defecte 0)
if nargin < 2, t_encesa = 0; end
D = readmatrix(fitxer, 'FileType', 'text', 'CommentStyle', '#');
t = D(:,1) - t_encesa;  h = max(D(:,2), 0);
ok = ~isnan(t) & ~isnan(h);
t = t(ok);  h = h(ok);
[t, iu] = unique(t);  h = h(iu);
pa_fun = @(tt) pressio_ISA(interp1(t, h, min(max(tt, t(1)), t(end)), 'linear'));
fprintf('Trajectòria carregada: %d punts, h(t_final) = %.1f km\n', numel(t), h(end)/1e3);
end
