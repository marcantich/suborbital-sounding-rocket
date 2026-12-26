function val = valida_FINAL(par, cfg, mot, sim, geo)
% VALIDA_FINAL  Torna a calcular el motor amb el solver original de FINAL.m i el compara.
%
% El solver original acobla geometria i balística dins del mateix bucle temporal i fa servir les
% subfuncions originals (derPV, calculateR, maskedContourFinder...) a través de variables globals.
% Aquí s'omplen aquestes globals amb el motor dissenyat i es reprodueix el bucle de FINAL.m.
% Diferències respecte de l'original: s'ha tret la crida duplicada a offsetU i es fa servir
% avanca_front (vectoritzat) en lloc d'offsetU/propagate, que són molt lents.
% Si les corbes de Pc coincideixen, el model desacoblat de simula_motor.m queda validat.
global patm tplot eps At c pc0 n rhob k T R M dia length Acasing mesh_s mesh_a mask maxP %#ok<GVMIS>

patm = par.pa_SL;  tplot = 1e9;
eps  = mot.eps;  At = mot.At;
c    = par.prop.a;  pc0 = par.prop.p0;  n = par.prop.n;  rhob = mot.rho;
k    = par.prop.gamma_t;  T = par.prop.T_ef;  M = par.prop.M;  R = par.Ru/M;
dia  = geo.gra.D_int;  length = mot.L;  Acasing = pi*dia^2/4;
mesh_s = geo.gra.h;  mesh_a = mesh_s^2;  mask = geo.gra.mask;
if ~cfg.extrems_inhibits
    warning('valida_FINAL: el solver original només admet extrems inhibits; la comparació no és vàlida.');
end

U = geo.gra.U;  maxP = 0;
ws = warning('off','all');
t = 0;  O = zeros(1,4);
O(1,1) = patm;
[~, O(1,2), O(1,3)] = maskedContourFinder(U, mask);
O(1,2) = O(1,2)*mesh_s;  O(1,3) = O(1,3)*mesh_a;  O(1,4) = calculateR(O(1,1));
i = 1;  opt = optimset('Display', 'off');
while true
    if O(i,1) > maxP, maxP = O(i,1); end
    if O(i,1) < 0.1*maxP || i > 5000 || O(i,2) <= 0, break; end
    deri = derPV(O(i,1), O(i,2), O(i,4));
    Vi   = (Acasing - O(i,3))*length;
    fact = abs(deri/(O(i,1)*Vi));
    tstep = min(max(0.05/fact, 1e-2), cfg.dt_valida);
    U = avanca_front(U, O(i,4)*tstep/mesh_s);
    [~, O(i+1,2), O(i+1,3)] = maskedContourFinder(U, mask);
    O(i+1,2) = O(i+1,2)*mesh_s;  O(i+1,3) = O(i+1,3)*mesh_a;
    Vf  = (Acasing - O(i+1,3))*length;
    fun = @(P) P*Vf - O(i,1)*Vi - derPV(P, O(i+1,2), calculateR(P))*tstep;   % beta = 1 (implícit)
    O(i+1,1) = fsolve(fun, (deri*tstep + O(i,1)*Vi)/Vf, opt);
    O(i+1,4) = calculateR(O(i+1,1));
    i = i + 1;  t(i) = t(i-1) + tstep;     %#ok<AGROW>
end
warning(ws);

val.t = t(:);  val.Pc = O(:,1);
val.err_Pcmax = 100*(max(val.Pc)/sim.Pc_max - 1);
fprintf('\n=== Validació amb el solver original (FINAL.m) ===\n');
fprintf('  Pc_max: original %.3f MPa | simula_motor %.3f MPa (%+.1f %%)\n', ...
        max(val.Pc)/1e6, sim.Pc_max/1e6, val.err_Pcmax);
figure('Name','Validació FINAL.m','Color','w'); hold on; grid on; box on;
plot(sim.t, sim.Pc/1e6, 'b-', 'LineWidth', 1.5, 'DisplayName', 'simula\_motor (geometria precalculada)');
plot(val.t, val.Pc/1e6, 'r--o', 'MarkerSize', 3, 'DisplayName', 'solver de FINAL.m');
xlabel('t [s]'); ylabel('P_c [MPa]'); legend('Location','best'); title('Validació del model balístic');
end
