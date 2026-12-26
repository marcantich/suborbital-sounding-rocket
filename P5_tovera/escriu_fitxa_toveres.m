function fitxer = escriu_fitxa_toveres(est, dir_out)
% ESCRIU_FITXA_TOVERES  Fitxa de l'estudi de toveres (Markdown) i contorns (CSV).
if ~exist(dir_out, 'dir'), mkdir(dir_out); end
fitxer = fullfile(dir_out, 'fitxa_toveres.md');
f = fopen(fitxer, 'w', 'n', 'UTF-8');  cl = onCleanup(@() fclose(f));
w = @(varargin) fprintf(f, varargin{:});
veh = est.veh;  T = est.tria;
nc = {'It', 'Impuls total'; 'dv', 'Delta v'; 'rm', 'Rendiment / massa'};
nomE = {'Etapa 1: motor sòlid', 'Etapa 2: motor líquid'};
crit = struct('It', 'impuls total', 'dv', 'Delta v', 'rm', 'rendiment / massa');

w('# Fitxa de toveres: %s\n\n', veh.nom);
w('Generada per `estudi_toveres.m` el %s.\n\n', char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm')));

for e = 1:2
    H = est.hist{e};
    if e == 1
        tv = veh.par.tov;  Dt = veh.E1.Dt;  ee = veh.E1.eps;  g = veh.par.prop.gamma_n;  eta = veh.par.eta.CF;
    else
        tv = veh.in.tov;  Dt = veh.liq.Dt;  ee = veh.in.eps;  g = veh.in.gamma;
        eta = veh.E2.F_vac/(CF_ideal(g, ee, veh.in.Pc, 0)*veh.in.Pc*veh.liq.At);
    end
    c = contorn_tovera(Dt, ee, tv);
    pe_pc = pr_de_eps(g, ee);
    s = est.R{e}.(T(e).perfil);

    w('## %s\n\n', nomE{e});
    w('Criteri principal: **%s**. Restricció activa: %s.\n\n', crit.(T(e).criteri), T(e).actiu);
    w('| Magnitud | Valor |\n|---|---|\n');
    w('| Perfil | %s |\n', T(e).perfil);
    w('| Relació d''àrees (referència -> triada) | %.2f -> %.2f |\n', est.veh_ref_eps(e), ee);
    w('| Diàmetre de gola / sortida | %.1f / %.1f mm |\n', 1e3*c.Dt, 1e3*c.De);
    w('| Longitud del divergent | %.0f mm |\n', 1e3*c.L_div);
    w('| Angle inicial / de sortida | %.1f / %.1f graus |\n', c.theta_n, c.theta_e);
    w('| Factor de divergència | %.4f |\n', c.lambda);
    w('| Massa de la tovera %s | %.2f kg |\n', ...
      subsref({'(convergent + divergent)', '(només divergent)'}, substruct('{}', {e})), s.m_tov(T(e).i));
    w('| gamma / eta_CF efectiu | %.4f / %.4f |\n', g, eta);
    w('| p_e / p_c | %.5f |\n', pe_pc);
    w('| p_e mínima / màxima (fase útil) | %.1f / %.1f kPa |\n', min(H.pe(H.util))/1e3, max(H.pe(H.util))/1e3);
    w('| p_e / p_a mínima (despreniment si < %.1f) | %.2f |\n', est.ct.k_sep, H.pe_pa_min);
    k = find(diff(sign(H.pe - H.pa)) ~= 0 & H.util(1:end-1));
    if isempty(k)
        if H.pe(1) > H.pa(1), txt = 'sempre subexpandida (p_e > p_a)'; else, txt = 'sempre sobreexpandida (p_e < p_a)'; end
    else
        txt = strjoin(arrayfun(@(i) sprintf('t = %.1f s, h = %.1f km', H.t(i), H.h(i)/1e3), k', ...
                               'UniformOutput', false), '; ');
    end
    w('| Instant(s) de tovera adaptada | %s |\n', txt);
    w('| C_F a l''encesa útil / final útil | %.3f / %.3f |\n', H.CF(find(H.util,1)), H.CF(find(H.util,1,'last')));
    w('| Isp mitjana en vol | %.1f s |\n', H.Isp_mitja);
    w('| Impuls total | %.1f kN s |\n', H.It/1e3);
    w('| Delta v propulsiu | %.1f m/s |\n\n', H.dv);

    w('### Tres criteris (només punts que compleixen les restriccions)\n\n');
    w('| Criteri | Perfil | eps | It [kN s] | Delta v [m/s] | m tovera [kg] | De [mm] | L [mm] | pe/pa mín |\n');
    w('|---|---|---|---|---|---|---|---|---|\n');
    for p = {'conica', 'campana'}
        s = est.R{e}.(p{1});
        for q = 1:3
            i = est.R{e}.opt.(p{1}).(nc{q,1});
            if isnan(i), continue, end
            w('| %s | %s | %.2f | %.1f | %.1f | %.2f | %.0f | %.0f | %.2f |\n', nc{q,2}, p{1}, s.eps(i), ...
              s.It(i)/1e3, s.dv(i), s.m_tov(i), 1e3*s.De(i), 1e3*s.L(i), s.pe_pa(i));
        end
    end
    w('\n');

    % Contorn
    csv = fullfile(dir_out, sprintf('contorn_tovera_E%d.csv', e));
    writetable(table(round(1e3*c.x, 3), round(1e3*c.r, 3), 'VariableNames', {'x_mm', 'r_mm'}), csv);
    w('Contorn del divergent (x = 0 a la gola): `contorn_tovera_E%d.csv`.\n\n', e);
end

w('## Efecte sobre el vol\n\n| Magnitud | Referència | Toveres triades |\n|---|---|---|\n');
a = est.vol_ref;  b = est.vol;
w('| Apogeu [km] | %.2f | %.2f |\n', a.apogeu/1e3, b.apogeu/1e3);
w('| Temps de microgravetat [s] | %.1f | %.1f |\n', a.t_ug, b.t_ug);
w('| Acceleració màxima [g0] | %.2f | %.2f |\n', a.a_max, b.a_max);
w('| Massa a l''enlairament [kg] | %.1f | %.1f |\n', a.m0, b.m0);
w('| Etapa 1: distància de l''impacte a la costa [km] | %.1f | %.1f |\n\n', est.ver_ref.d_costa(2), est.ver.d_costa(2));

w('## Comprovació del model de tovera del sòlid contra CEA (buit, 2.5 MPa)\n\n| eps | Isp CEA [s] | error del model [%%] |\n|---|---|---|\n');
v = veh.par.prop.CEA_vac;
for k = 1:numel(v.eps), w('| %.0f | %.1f | %+.1f |\n', v.eps(k), v.Isp(k), veh.par.prop.err_Isp_vac(k)); end

w('\n## Hipòtesis i limitacions\n\n');
w('- Tovera isentròpica 1D amb gamma constant. La del líquid (%.3f) no està calibrada contra un escombrat de CEA.\n', veh.in.gamma);
w('- Gola constant: no es modela l''erosió de la gola del sòlid, que faria baixar Pc i eps durant la combustió.\n');
w('- Flux bifàsic i capa límit dins d''eta_CF constant; la divergència només es corregeix en canviar de perfil.\n');
w('- Despreniment del flux amb el criteri empíric de Summerfield (p_e < %.1f p_a).\n', est.ct.k_sep);
w('- Angles de la campana llegits aproximadament del gràfic de Rao: cal comprovar-los.\n');
w('- Massa de la tovera: paret ablativa de gruix constant per un factor d''unions.\n');
end
