function U = avanca_front(U, d)
% AVANCA_FRONT  Fa avançar la superfície de combustió una distància d [cel·les].
%
% És el mateix esquema que offsetU.m + propagate.m del codi original (equació de conjunts de nivell
% U_t + |grad U| = 0 amb derivades upwind, que respecten la condició d'entropia), però:
%   - vectoritzat (unes 100 vegades més ràpid que els dos bucles de propagate.m);
%   - amb el pas limitat per la condició CFL (0.5 cel·les), en lloc del límit (1+U)/|grad U|,
%     que en alguns casos feia passos molt petits.
t = 0;
while t < d - 1e-12
    dU = gradient_upwind(U);
    if ~any(dU(:) > 0), break; end
    ts = min(0.5, d - t);
    U  = U - dU*ts;
    U(U < -1) = -1;
    U(U >  1) =  1;
    t  = t + ts;
end
end

function dU = gradient_upwind(U)
% Equivalent vectoritzat de propagate.m
[n1, n2] = size(U);
Dm_y = [zeros(1,n2); diff(U,1,1)];     % U(i,j) - U(i-1,j)
Dp_y = [diff(U,1,1); zeros(1,n2)];     % U(i+1,j) - U(i,j)
Dm_x = [zeros(n1,1), diff(U,1,2)];     % U(i,j) - U(i,j-1)
Dp_x = [diff(U,1,2), zeros(n1,1)];     % U(i,j+1) - U(i,j)
dU = sqrt(max(Dm_y,0).^2 + min(Dp_y,0).^2 + max(Dm_x,0).^2 + min(Dp_x,0).^2);
dU(U <= -1) = 0;
end
