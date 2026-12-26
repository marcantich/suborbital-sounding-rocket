function [F, CF, sep] = tovera_empenyiment(par, mot, Pc, pa)
% TOVERA_EMPENYIMENT  Empenyiment amb tovera isentròpica 1D (mateix model que FINAL.m).
%   F = eta_CF * CF * Pc * At
% Si la pressió de sortida baixa de 0.4 pa (criteri de Summerfield, com a FINAL.m), el flux es
% desenganxa: l'expansió s'atura a pe = 0.4 pa i es fa servir la relació d'àrees en aquell punt.
g   = par.prop.gamma_n;
pre = pr_de_eps(g, mot.eps);
prc = (2/(g+1))^(g/(g-1));

pr  = pre*ones(size(Pc));
ee  = mot.eps*ones(size(Pc));
sep = Pc*pre < 0.4*pa;
for k = find(sep(:))'
    pr(k) = min(0.4*pa(k)/Pc(k), prc);
    ee(k) = eps_de_pr(g, pr(k));
end
CFm = sqrt(2*g^2/(g-1) * (2/(g+1))^((g+1)/(g-1)) .* (1 - pr.^((g-1)/g)));
CF  = par.eta.CF * (CFm + (pr - pa./Pc).*ee);
F   = max(CF.*Pc*mot.At, 0);
end
