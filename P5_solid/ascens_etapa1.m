function tr = ascens_etapa1(par, cfg, sim)
% ASCENS_ETAPA1  Ascens rectilini durant la combustió de l'etapa 1 (mateixes hipòtesis que P2).
%
% Massa puntual, trajectòria recta amb l'elevació de l'apuntat (alpha = 74 graus), C_D constant (H-02)
% i atmosfera ISA/US76 (rho_atm.m de la fase P1). Serveix per a dues coses:
%   - la pressió ambient al llarg de la combustió, pa(t), per corregir l'empenyiment amb l'altitud;
%   - l'acceleració que nota l'experiment, (F - D)/m, que és la que limita MIS-04.
% La trajectòria definitiva es calcula amb OpenRocket (apartat 7.9).
al = deg2rad(par.tray.elev);
S  = pi*cfg.D^2/4;
Re = 6371e3;
Ff = griddedInterpolant(sim.t, sim.F, 'linear', 'nearest');
mf = griddedInterpolant(sim.t, sim.m, 'linear', 'nearest');
dens = @(h) reshape(rho_atm(max(h(:)',0)), size(h));
drag = @(v, h) 0.5*dens(h).*v.^2*par.tray.Cd*S;
gfun = @(h) par.g0*(Re./(Re + max(h,0))).^2;

rhs = @(t, s) [ accel(Ff(t), drag(s(1), s(2)), mf(t), gfun(s(2))*sin(al), s(1)) ;
                s(1)*sin(al) ];
opt = odeset('RelTol', 1e-6, 'MaxStep', 0.05);
[t, X] = ode45(rhs, sim.t, [0; 0], opt);

tr.t  = t;  tr.v = X(:,1);  tr.h = X(:,2);
tr.D  = drag(tr.v, tr.h);
tr.a_sens = (Ff(t) - tr.D)./(mf(t)*par.g0);          % acceleració que nota l'experiment [g0]
p  = pressio_ISA(tr.h);
Tk = p./(dens(tr.h)*287.05287);
tr.Mach = tr.v./sqrt(1.4*287.05287*Tk);
% Pèrdues de velocitat de l'etapa 1 (per comparar amb el pressupost de P2)
tr.dv_ideal = trapz(t, Ff(t)./mf(t));
tr.dv_D     = trapz(t, tr.D./mf(t));
tr.dv_g     = trapz(t, gfun(tr.h)*sin(al).*(tr.v > 0));
tr.pa_fun = @(tt) pressio_ISA(interp1(t, tr.h, min(max(tt, t(1)), t(end)), 'linear'));
end

function a = accel(F, D, m, gs, v)
% A la rampa (v = 0) el vehicle no es mou fins que l'empenyiment supera el pes
a = (F - D)/m - gs;
if v <= 0, a = max(a, 0); end
end
