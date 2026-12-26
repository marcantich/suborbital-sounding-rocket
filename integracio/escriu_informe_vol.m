function fitxer = escriu_informe_vol(veh, vol, ver, cf, mis, dir_out, mc)
% ESCRIU_INFORME_VOL  Informe de la simulació de vol (Markdown): seqüència, esdeveniments i requisits.
if nargin < 7, mc = []; end
if ~exist(dir_out, 'dir'), mkdir(dir_out); end
fitxer = fullfile(dir_out, 'informe_vol.md');
f = fopen(fitxer, 'w', 'n', 'UTF-8');  c = onCleanup(@() fclose(f));
w = @(varargin) fprintf(f, varargin{:});

w('# Informe de vol: %s\n\n', veh.nom);
w('Simulació de `simula_vol.m`, %s. Guiat: **%s**, elevació %.2f graus, azimut %.2f graus; Cd: **%s**; apagada de l''etapa 2: **%s**.\n\n', ...
  char(datetime('now', 'Format', 'yyyy-MM-dd HH:mm')), cf.guiat, vol.elev, vol.az, cf.cd_model, cf.apagada_E2);
if ver.ok, w('**Resultat: el vehicle COMPLEIX la missió.**\n\n'); else, w('**Resultat: el vehicle NO compleix la missió.**\n\n'); end

w('## Requisits\n\n| Requisit | Criteri | Valor | Compleix |\n|---|---|---|---|\n');
for k = 1:numel(ver.items)
    it = ver.items(k);  if it.ok, s = 'Sí'; else, s = '**No**'; end
    w('| %s | %s | %s | %s |\n', it.id, it.criteri, it.valor, s);
end

w('\n## Esdeveniments\n\n| Esdeveniment | t [s] | h [km] | V [m/s] | Mach |\n|---|---|---|---|---|\n');
cm = vol.cami;
ev = {'Final de la combustió de l''etapa 1', vol.t.bo1; 'Separació 1', vol.t.s1; 'Encesa de l''etapa 2', vol.t.ig2; ...
      'Apagada de l''etapa 2 i separació de la càpsula', vol.t.c2; 'Apogeu', vol.t_apogeu; ...
      'Inici de la microgravetat (a < 1e-3 g0)', vol.t_ug_ini; 'Obertura del paracaigudes pilot', vol.t.drogue; ...
      'Obertura del paracaigudes principal', vol.t.main; 'Amaratge', vol.capsula.t_imp};
for k = 1:size(ev, 1)
    [~, i] = min(abs(cm.t - ev{k,2}));
    w('| %s | %.1f | %.2f | %.0f | %.2f |\n', ev{k,1}, cm.t(i), cm.h(i)/1e3, cm.V(i), cm.M(i));
end
w('\nAngle de trajectòria a l''apagada de l''etapa 2: %.1f graus. Pressió dinàmica màxima: %.1f kPa a %.1f km. Mach màxim: %.2f.\n', ...
  vol.c2.gam, vol.q_max/1e3, vol.h_qmax/1e3, vol.M_max);
if strcmpi(cf.apagada_E2, 'apogeu')
    w('Apagada de l''etapa 2 als %.2f s de %.1f s; propergol sobrant: %.2f kg.\n', vol.E2_tall, veh.E2.tb, vol.E2_marge_prop);
end

w('\n## Acceleració màxima per fase\n\n| Fase | a màx. [g0] |\n|---|---|\n');
fn = fieldnames(vol.a_fase);
for k = 1:numel(fn), w('| %s | %.2f |\n', fn{k}, vol.a_fase.(fn{k})); end

w('\n## Impactes\n\n| Objecte | Distància [km] | Latitud | Longitud | Distància a la costa [km] |\n|---|---|---|---|---|\n');
o = {'Càpsula', vol.capsula; 'Etapa 1', vol.E1g; 'Etapa 2', vol.E2g};
for k = 1:3, w('| %s | %.1f | %.4f | %.4f | %.1f |\n', o{k,1}, o{k,2}.s_imp/1e3, o{k,2}.lat, o{k,2}.lon, ver.d_costa(k)); end
w('\nPunt objectiu de P1: (%.2f, %.2f), a %.1f km.\n', mis.obj(1), mis.obj(2), mis.d/1e3);

if ~isempty(mc)
    v = mc.valid;  nv = sum(v);
    w('\n## Monte Carlo (%d vols, %d vàlids)\n\n| Magnitud | Mitjana | Desv. típ. | Mínim | Màxim |\n|---|---|---|---|---|\n', mc.N, nv);
    q = {'Apogeu [km]', mc.apogeu/1e3; 't_ug [s]', mc.t_ug; 'a màx. [g0]', mc.a_max; 'Abast de la càpsula [km]', mc.s_imp/1e3};
    for k = 1:size(q,1), x = q{k,2}(v); w('| %s | %.2f | %.2f | %.2f | %.2f |\n', q{k,1}, mean(x), std(x), min(x), max(x)); end
    w('\n### Zona de recuperació de la càpsula\n\nCentre (%.3f, %.3f), radi **%.1f km** (%s). Impacte nominal a %.1f km de l''objectiu.\n', ...
      mc.obj, mc.R_obj, mc.R_obj_font, mc.d_obj_nom);
    w('**Missions fora de la zona de recuperació: %d de %d (%.1f %%).**\n', sum(mc.fora), nv, 100*sum(mc.fora)/nv);
    w('\n### Dispersió i seguretat dels impactes (TRJ-02, d_seg = %.0f km)\n\n', mc.d_seg);
    w('| Objecte | R50 [km] | R95 [km] | El·lipse 3σ, semieixos [km] | Segurs | Al mar a < d_seg | A terra | Distància mínima a la costa [km] |\n|---|---|---|---|---|---|---|---|\n');
    for j = 1:3
        o = mc.obj_stats(j);
        w('| %s | %.1f | %.1f | %.1f × %.1f | %d | %d | %d | %.1f |\n', o.nom, o.R50, o.R95, o.semieixos_3s, ...
          o.n_segur, o.n_prop, o.n_terra, o.d_min);
    end
    w('\n### Compliment per requisit\n\n| Requisit | Criteri | Vols que compleixen |\n|---|---|---|\n');
    for j = 1:numel(mc.requisits)
        w('| %s | %s | %d de %d (%.1f %%) |\n', mc.requisits(j).id, mc.requisits(j).criteri, ...
          sum(mc.req(v,j)), nv, 100*sum(mc.req(v,j))/nv);
    end
    w('\nVols que compleixen **tots** els requisits: %d de %d (%.1f %%).\n', sum(mc.ok), nv, 100*sum(mc.ok)/nv);
    w('\nFigures: `figures/fig_mapa_montecarlo.png`, `figures/fig_mapa_montecarlo_detall.png`,`figures/fig_montecarlo.pdf`.\n');
end
end
