function F = empenyiment_vol(etapa, E, x, pa)
% EMPENYIMENT_VOL  Empenyiment de cada etapa amb la pressió exterior real pa [Pa].
%
%   Etapa 1 (sòlid): x = Pc [Pa]. Mateix model que tovera_empenyiment.m (tovera isentròpica 1D amb la
%       gamma calibrada amb CEA, eta_CF, criteri de despreniment de Summerfield pe < 0.4 pa), però amb
%       pe/pc precalculada (E.pre) per no fer un fzero a cada pas de la integració.
%       Camps: E.At, E.eps, E.pre, E.gn, E.etaCF.
%   Etapa 2 (líquid): x no s'usa. F = F_buit - pa*Ae (F_buit = cabal x Isp al buit x g0, de dimensiona_liq).
%       Camps: E.F_vac, E.Ae.
switch etapa
    case 1
        Pc = x;
        if Pc <= 0, F = 0; return; end
        g = E.gn;  pr = E.pre;  ee = E.eps;
        if Pc*pr < 0.4*pa                                   % despreniment del flux a la tovera
            prc = (2/(g+1))^(g/(g-1));
            pr = min(0.4*pa/Pc, prc);
            ee = eps_de_pr(g, pr);
        end
        CFm = sqrt(2*g^2/(g-1) * (2/(g+1))^((g+1)/(g-1)) * (1 - pr^((g-1)/g)));
        F = max(E.etaCF*(CFm + (pr - pa/Pc)*ee)*Pc*E.At, 0);
    case 2
        F = max(E.F_vac - pa*E.Ae, 0);
end
end
