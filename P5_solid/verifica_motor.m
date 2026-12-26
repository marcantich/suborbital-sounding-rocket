function ver = verifica_motor(par, cfg, mot, sim, geo, mostra)
% VERIFICA_MOTOR  Comprova els requisits del motor i suggereix què canviar si no es compleixen.
if nargin < 6, mostra = true; end
r = par.req;

Pc_disp = sim.Pc_max*(1 + r.marge_Pc);
c(1) = item('Pc_max (amb marge) < 10 MPa  [MOT-01]', Pc_disp <= r.Pc_lim, ...
    sprintf('%.2f MPa (x%.2f = %.2f MPa)', sim.Pc_max/1e6, 1+r.marge_Pc, Pc_disp/1e6), ...
    'Baixeu cfg.Pc_max.');
a_chk = acceleracio_criteri(cfg, sim);
c(2) = item('Acceleració màxima <= 10 g0   [MIS-04]', a_chk <= r.a_max, ...
    sprintf('%.2f g0 amb arrossegament / %.2f g0 només F/m (criteri: %s)', ...
            max(sim.a_sens), sim.a_max, ternari(cfg.a_amb_arrossegament, '(F-D)/m', 'F/m')), ...
    ['Feu el gra més regressiu (finocyl: ranures més llargues o més amples; estrella: puntes més ' ...
     'profundes), baixeu cfg.Pc_max (crema més lent) o augmenteu cfg.D (més gruix de propergol).']);
c(3) = item('Propergol residual <= 5 %', sim.f_residual <= r.sliver_max, ...
    sprintf('%.1f %% (%.1f kg)', 100*sim.f_residual, sim.m_residual), ...
    'Reduïu els racons entre ranures/puntes (més ranures o més estretes) o canvieu de tipus de gra.');
c(4) = item('Isp lliurada (en vol) >= Isp suposada a P4', sim.Isp >= par.req.Isp1*0.99, ...
    sprintf('%.1f s (P4: %.1f s)', sim.Isp, par.req.Isp1), ...
    'No és un error: el bucle P4-P5 (secció 6) recalcula la massa de propergol amb aquesta Isp.');
c(5) = item(sprintf('Relació gola/canal J <= %.1f (canal)', r.J_max), mot.J <= r.J_max, ...
    sprintf('J = %.2f', mot.J), ...
    ['Canal inicial massa petit per a aquesta gola: el flux al canal seria gairebé sònic i hi hauria ' ...
     'combustió erosiva (no modelitzada). Augmenteu el nucli, les valls o les ranures, o pugeu cfg.Pc_max.']);
web  = sim.y <= geo.y_web & sim.t > sim.t_Pc_max;          % combustió principal, abans dels residus
Pmin = min(sim.Pc(web));
if isempty(Pmin), Pmin = sim.Pc_max; end
c(6) = item('Pc durant la combustió >= 1.5 MPa (orientatiu)', Pmin >= 1.5e6, ...
    sprintf('mínim %.2f MPa (fins que el front toca la carcassa)', Pmin/1e6), ...
    'A baixa pressió l''alumini crema malament (eta_c* més baix). Gra menys regressiu o Pc_max més alta.');
LD = mot.L/mot.D;
c(7) = item('Esveltesa del gra 1 <= L/D <= 10 (orientatiu)', LD >= 1 && LD <= 10, ...
    sprintf('L = %.2f m, L/D = %.1f', mot.L, LD), ...
    'Si L/D és molt petit, reduïu D; si és molt gran, augmenteu-lo.');

ver.items = c;
ver.ok_obligatoris = all([c([1 2 3 5]).ok]);

if mostra
    fprintf('\n=== Verificació del motor ===\n');
    for k = 1:numel(c)
        if c(k).ok, s = '  OK '; else, s = ' [NO]'; end
        fprintf('%s %-46s %s\n', s, c(k).nom, c(k).valor);
    end
    if ver.ok_obligatoris
        fprintf('\n  >> Els requisits obligatoris (1, 2, 3 i 5) es compleixen. Continueu a la secció 6.\n');
    else
        fprintf('\n  >> Cal iterar. Suggeriments:\n');
    end
    for k = 1:numel(c)
        if ~c(k).ok, fprintf('     - %s: %s\n', c(k).nom, c(k).suggeriment); end
    end
    % Diagnosi de la forma de la corba
    Fr = sim.F(sim.F > 0.1*sim.F_max);
    fprintf('\n  Forma de l''empenyiment: F_inicial/F_final = %.2f (ideal per a a constant: R1 = %.2f)\n', ...
            Fr(find(Fr > 0.5*max(Fr),1))/Fr(find(Fr > 0.5*max(Fr),1,'last')), ...
            cfg.m0_vehicle/(cfg.m0_vehicle - mot.mp));
end
end

function s = ternari(c, a, b)
if c, s = a; else, s = b; end
end

function s = item(nom, ok, valor, sug)
s = struct('nom', nom, 'ok', logical(ok), 'valor', valor, 'suggeriment', sug);
end
