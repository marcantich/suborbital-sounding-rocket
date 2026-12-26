function a = acceleracio_criteri(cfg, sim)
% ACCELERACIO_CRITERI  Acceleració que es compara amb MIS-04 [g0].
%   cfg.a_amb_arrossegament = true : acceleració que nota l'experiment, (F - D)/m (físicament correcta,
%                                    però depèn del C_D suposat a H-02)
%   cfg.a_amb_arrossegament = false: F/m (criteri conservador, sense arrossegament)
if cfg.a_amb_arrossegament && isfield(sim, 'a_sens')
    a = max(sim.a_sens);
else
    a = sim.a_max;
end
end
