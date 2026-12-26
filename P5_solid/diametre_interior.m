function [D_int, t_carc, MEOP] = diametre_interior(par, D, Pc_max)
% DIAMETRE_INTERIOR  Diàmetre exterior del gra a partir del diàmetre del vehicle.
% Carcassa de paret prima: t = MEOP * r / (sigma_y / FS), amb MEOP = Pc_max * (1 + marge).
MEOP   = Pc_max * (1 + par.req.marge_Pc);
t_carc = max(par.carc.t_min, MEOP*(D/2)/(par.carc.sigma_y/par.carc.FS));
D_int  = D - 2*(t_carc + par.carc.t_aill);
end
