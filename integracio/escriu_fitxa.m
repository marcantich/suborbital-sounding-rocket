function fitxer = escriu_fitxa(veh, dir_out)
% ESCRIU_FITXA  Fitxa tècnica del vehicle dissenyat (Markdown), per llegir-la i copiar-ne valors a l'informe.
if ~exist(dir_out, 'dir'), mkdir(dir_out); end
fitxer = fullfile(dir_out, 'fitxa_vehicle.md');
f = fopen(fitxer, 'w', 'n', 'UTF-8');  c = onCleanup(@() fclose(f));
w = @(varargin) fprintf(f, varargin{:});
cv = veh.cv;  E1 = veh.E1;  E2 = veh.E2;  liq = veh.liq;  in = veh.in;  mot = veh.mot;  s = veh.sim_E1;
pv = veh.pv;  p4 = veh.p4;  par = veh.par;

w('# Fitxa del vehicle: %s\n\n', veh.nom);
w('Generada per `dissenya_vehicle.m` el %s.\n\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm')));
w('## Resum\n\n| Magnitud | Valor |\n|---|---|\n');
w('| Massa a l''enlairament (repartiment P4) | %.1f kg |\n', veh.m0_P4);
w('| Massa a l''enlairament (simulador, massa inert E1: %s) | %.1f kg |\n', cv.massa_E1_vol, veh.m0);
w('| Delta v ideal / etapa 1 / etapa 2 | %.1f / %.1f / %.1f m/s |\n', veh.dv_ideal, veh.dv_ideal - cv.dv2, cv.dv2);
w('| Diàmetre etapa 1 / etapa 2 i càpsula | %.2f / %.2f m |\n', cv.D1, cv.D2);
w('| Longitud total | %.2f m (L/D1 = %.1f) |\n', veh.L_total, veh.L_total/cv.D1);
w('| Càpsula (càrrega útil + recuperació) | %.1f kg |\n\n', veh.m_fl);

w('## Masses per fase del vol\n\n| Instant | Massa [kg] |\n|---|---|\n');
w('| Enlairament | %.1f |\n', veh.m0);
w('| Final de la combustió de l''etapa 1 | %.1f |\n', veh.m0 - E1.m_exp);
w('| Separació 1 (cau l''etapa 1: inert %.1f + residual %.1f kg) | %.1f |\n', E1.ms, E1.m_res, veh.m_fl + veh.mE2);
w('| Apagada de l''etapa 2 | %.1f |\n', veh.m_fl + E2.ms);
w('| Càpsula sola | %.1f |\n\n', veh.m_fl);

w('## Etapa 2: motor líquid HTP98/RP-1 (pressure-fed)\n\n| Magnitud | Valor |\n|---|---|\n');
w('| Empenyiment al buit / temps de combustió | %.2f kN / %.1f s |\n', E2.F_vac/1e3, E2.tb);
w('| Isp al buit / Pc / O/F | %.1f s / %.2f MPa / %.2f |\n', E2.Isp, in.Pc/1e6, in.OF);
w('| Cabal total / HTP / RP-1 | %.3f / %.3f / %.3f kg/s |\n', liq.mdot, liq.mdot_ox, liq.mdot_f);
w('| Gola / sortida (eps = %.0f) | %.1f mm / %.1f mm, pe = %.1f kPa |\n', in.eps, 1e3*liq.Dt, 1e3*liq.De, liq.Pe/1e3);
w('| Cambra: Vc / Dc / Lc | %.2f L / %.0f mm / %.0f mm |\n', 1e3*liq.Vc, 1e3*liq.Dc, 1e3*liq.Lc);
w('| Pressió dels dipòsits | %.2f MPa |\n', liq.p_dip/1e6);
w('| Dipòsit HTP / RP-1 (massa) | %.2f / %.2f kg |\n', liq.dip_ox.m, liq.dip_f.m);
w('| Heli + ampolla | %.2f + %.2f kg (ampolla de %.0f mm) |\n', liq.m_gas, liq.m_amp, 1e3*liq.D_amp);
w('| Llit catalític / cambra i tovera / injector | %.2f / %.2f / %.2f kg |\n', liq.m_cat, liq.m_motor, liq.m_inj);
w('| Tub estructural (%.2f m) | %.2f kg |\n', liq.L_pell, liq.m_pell);
w('| Vàlvules + regulador + aviònica | %.2f kg |\n', liq.m_est);
w('| Massa inert / propergol / índex estructural | %.2f kg / %.2f kg / %.4f |\n', E2.ms, E2.mp, E2.ms/(E2.ms + E2.mp));
w('| Llargada (amb tovera) | %.2f m |\n\n', liq.L_E2);

w('## Etapa 1: motor sòlid ADN/AN/GAP/Al\n\n| Magnitud | Valor |\n|---|---|\n');
w('| Gra | %s, longitud %.2f m, gruix %.0f mm, càrrega volumètrica %.0f %% |\n', descriu_gra(cv), mot.L, 1e3*veh.geo.y_web, 100*veh.geo.VL);
w('| Massa de propergol (cremada) | %.1f kg (%.1f kg) |\n', E1.mp, E1.m_exp);
w('| Gola / sortida / eps | %.1f mm / %.1f mm / %.2f |\n', 1e3*mot.Dt, 1e3*mot.De, mot.eps);
w('| Pc màxima / mitjana | %.2f / %.2f MPa |\n', s.Pc_max/1e6, s.Pc_mitja/1e6);
w('| Temps d''acció / empenyiment màxim | %.1f s / %.1f kN |\n', s.t_accio, s.F_max/1e3);
w('| Impuls total / Isp en vol / Isp a nivell del mar | %.0f kN s / %.1f s / %.1f s |\n', s.It/1e3, E1.Isp_vol, E1.Isp_SL);
w('| J (gola/canal) / residual | %.2f / %.1f %% |\n', mot.J, 100*s.f_residual);
w('| Carcassa / aïllament / tovera / ignitor | %.1f / %.1f / %.1f / %.1f kg |\n', pv.m_carc, pv.m_aill, pv.m_tov, par.altres.m_ignitor);
w('| Massa inert de l''etapa 1 (pressupost) / índex estructural | %.1f kg / %.3f |\n\n', E1.ms_pressupost, pv.eps1);
if isfield(pv, 'items_E1')
    w('### Pressupost de masses de l''etapa 1\n\n| Element | Massa [kg] |\n|---|---|\n');
    for k = 1:size(pv.items_E1, 1), w('| %s | %.2f |\n', pv.items_E1{k,1}, pv.items_E1{k,2}); end
    w('| **Total** | **%.2f** |\n\n', pv.ms1);
end

w('## Longituds\n\n| Tram | Longitud [m] |\n|---|---|\n');
for k = 1:size(veh.trams, 1), w('| %s | %.2f |\n', veh.trams{k,1}, veh.trams{k,2}); end
w('| **Total** | **%.2f** |\n', veh.L_total);
end

function s = descriu_gra(cv)
% Nom del gra per a la fitxa
if strcmpi(cv.gra.tipus, 'tub') && ~cv.extrems_inhibits
    s = sprintf('BATES de %d segments, canal %.2f R', cv.N_segments, cv.gra.r_port);
elseif strcmpi(cv.gra.tipus, 'tub')
    s = sprintf('tub amb els extrems inhibits, canal %.2f R', cv.gra.r_port);
else
    s = cv.gra.tipus;
end
end
