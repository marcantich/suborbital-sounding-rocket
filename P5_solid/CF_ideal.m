function CF = CF_ideal(g, eps, Pc, pa)
% CF_IDEAL  Coeficient d'empenyiment ideal (gamma constant), sense despreniment.
pr = pr_de_eps(g, eps);
CF = sqrt(2*g^2/(g-1) * (2/(g+1))^((g+1)/(g-1)) .* (1 - pr.^((g-1)/g))) + (pr - pa./Pc) .* eps;
end
