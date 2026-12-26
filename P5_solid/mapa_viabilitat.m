function T = mapa_viabilitat(par, Dvec, Pcvec, opc)
% MAPA_VIABILITAT  Estimació ràpida (sense simular) de quines combinacions diàmetre - pressió són viables.
%
% Per a cada diàmetre D i pressió mitjana Pc:
%   web  w   = f_web * R_int          (gruix de propergol que crema)
%   t_b      = w / r_b(Pc)
%   L_gra    = m_p / (rho * VL * pi R_int^2)
%   I_t      = m_p * Isp(Pc) * g0,   Isp = eta * Isp_SL,CEA(Pc)
% i es compara t_b amb el temps mínim que permet el límit d'acceleració:
%   - empenyiment constant:          t_b,min = I_t / (a_max g0 m_f)
%   - gra regressiu ideal (F/m cte): t_b,min = Isp ln(R1) / a_max
%
% opc.VL    : fracció de la secció ocupada per propergol (càrrega volumètrica), per defecte 0.80
% opc.f_web : web / R_int, per defecte 0.60
% És una estimació optimista (no té en compte l'arrossegament, que redueix l'acceleració, ni que la
% Pc no és constant): serveix per descartar zones, no per triar el punt final.

if nargin < 4, opc = struct; end
if ~isfield(opc,'VL'),    opc.VL = 0.80;    end
if ~isfield(opc,'f_web'), opc.f_web = 0.60; end

p   = par.prop;  g0 = par.g0;
p4  = iteracio_P4(par);                       % masses de referència de P4
mp  = par.req.mp1;  mf = p4.mf1;  R1 = p4.m0/p4.mf1;
eta = par.eta.cstar*par.eta.CF;
rho = p.rho_teo*p.f_rho;

[DD, PP] = ndgrid(Dvec, Pcvec);
D_int = zeros(size(DD));
for k = 1:numel(DD)
    D_int(k) = diametre_interior(par, DD(k), 1.3*PP(k));   % Pc_max ~ 1.3 Pc mitjana
end
Rint  = D_int/2;
w     = opc.f_web*Rint;
r     = p.a*(PP/p.p0).^p.n;
tb    = w./r;
Isp   = eta*interp1(p.taula_Pc, p.taula_IspSL, PP, 'pchip');
It    = mp*Isp*g0;
F     = It./tb;
a_cte = F./(mf*g0);                            % acceleració final amb empenyiment constant
tb_cte = It/(par.req.a_max*g0*mf);
tb_reg = Isp*log(R1)/par.req.a_max;
L     = mp./(rho*opc.VL*pi*Rint.^2);

T = table(DD(:), PP(:)/1e6, r(:)*1e3, w(:)*1e3, tb(:), F(:)/1e3, a_cte(:), tb_reg(:), L(:), L(:)./DD(:), ...
    'VariableNames', {'D_m','Pc_MPa','rb_mm_s','web_mm','tb_s','F_kN','a_Fcte_g','tb_min_regr_s','L_gra_m','L_sobre_D'});
T.viable_Fcte = T.a_Fcte_g <= par.req.a_max;
T.viable_regr = T.tb_s >= T.tb_min_regr_s;

% --- Gràfic
figure('Name','Mapa de viabilitat','Color','w','Position',[100 100 1000 420]);
subplot(1,2,1); hold on; grid on; box on;
cols = lines(numel(Dvec));
for i = 1:numel(Dvec)
    plot(Pcvec/1e6, tb(i,:), '-o', 'Color', cols(i,:), 'DisplayName', sprintf('D = %.2f m', Dvec(i)));
end
plot(Pcvec/1e6, tb_cte(1,:), 'k--', 'LineWidth', 1.5, 'DisplayName', 't_{b,min} empenyiment constant');
plot(Pcvec/1e6, tb_reg(1,:), 'k:',  'LineWidth', 1.5, 'DisplayName', 't_{b,min} gra regressiu ideal');
xlabel('P_c mitjana [MPa]'); ylabel('t_b [s]');
title('Temps de combustió (viable si queda per sobre de la línia)');
legend('Location','northeast');
subplot(1,2,2); hold on; grid on; box on;
plot(Dvec, L(:,1)./Dvec(:), 'k-o');
xlabel('D [m]'); ylabel('L_{gra} / D [-]'); title('Esveltesa del gra');
yline(2,'--','L/D = 2');

fprintf('\n=== Mapa de viabilitat (VL = %.2f, web = %.2f R_int, eta = %.3f) ===\n', opc.VL, opc.f_web, eta);
fprintf('  t_b mínim: %.1f s amb empenyiment constant | %.1f s amb gra regressiu ideal (Pc = %.0f MPa)\n', ...
        tb_cte(1,ceil(end/2)), tb_reg(1,ceil(end/2)), Pcvec(ceil(end/2))/1e6);
disp(T(:, {'D_m','Pc_MPa','rb_mm_s','web_mm','tb_s','F_kN','a_Fcte_g','tb_min_regr_s','L_gra_m','viable_Fcte','viable_regr'}));
end
