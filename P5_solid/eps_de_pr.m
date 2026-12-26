function eps = eps_de_pr(g, pr)
% EPS_DE_PR  Relació d'àrees de la tovera ideal per a una relació de pressions pr = pe/pc.
% Mateixa relació isentròpica que FINAL.m (expansió 1D, gamma constant).
a  = ((g+1)/2)^(1/(g-1));
b  = (g+1)/(g-1);
eps = 1 ./ (a .* pr.^(1/g) .* sqrt(b .* (1 - pr.^((g-1)/g))));
end
