function pr = pr_de_eps(g, eps)
% PR_DE_EPS  Relació de pressions pe/pc (branca supersònica) per a una relació d'àrees eps.
% Substitueix el fsolve de FINAL.m per un fzero amb interval tancat (sempre convergeix).
prc = (2/(g+1))^(g/(g-1));               % relació crítica (gola)
pr  = zeros(size(eps));
for k = 1:numel(eps)
    if eps(k) <= 1
        pr(k) = prc;
    else
        f = @(lp) log(eps_de_pr(g, exp(lp))) - log(eps(k));
        pr(k) = exp(fzero(f, [log(1e-12), log(prc*0.9999)]));
    end
end
end
