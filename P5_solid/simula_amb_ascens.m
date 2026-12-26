function sim = simula_amb_ascens(par, cfg, mot, geo, pa_fun)
% SIMULA_AMB_ASCENS  Simula el motor acoblat a l'ascens de l'etapa 1.
%
% L'empenyiment depèn de la pressió exterior i, per tant, de l'altitud; l'altitud depèn de
% l'empenyiment. Es resol per passades: motor a nivell del mar -> ascens -> motor amb pa(h(t)) -> ...
% Si es dona pa_fun (p. ex. d'OpenRocket), es fa servir directament i no es calcula l'ascens.
if nargin >= 5 && ~isempty(pa_fun)
    sim = simula_motor(par, cfg, mot, geo, pa_fun);
    sim.a_sens = sim.a;  sim.tr = [];
    return
end
pa_fun = [];
for k = 1:cfg.passades_ascens
    sim = simula_motor(par, cfg, mot, geo, pa_fun);
    if ~cfg.model_ascens, break; end
    tr  = ascens_etapa1(par, cfg, sim);
    pa_fun = tr.pa_fun;
end
if cfg.model_ascens
    sim.tr     = tr;
    sim.a_sens = tr.a_sens;
    sim.h_bo   = tr.h(end);
    sim.v_bo   = tr.v(end);
else
    sim.tr = [];  sim.a_sens = sim.a;
end
sim.a_sens_max = max(sim.a_sens);
end
