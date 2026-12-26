"""Esquema del vehicle de dues etapes: (a) fases del vol, (b) masses de cada etapa, (c) evolució de la massa.

Ús: python fig_esquema_etapes.py sortida.pdf [masses.json]
Masses per defecte: vehicle final (iteració 3, resultats/ultim/resultats.mat). Amb el json
(el genera genera_figures_informe.m) es llegeixen de resultats.mat.
Versió anterior (rètols superposats): _old/fig_esquema_etapes_20261204.py
"""
import sys
import json
import numpy as np
from matplotlib.patches import Rectangle, Polygon
import estil

M = dict(ms1=46.89, mp1=194.99, ms2=65.87, mp2=58.21, mfl=60.0,
         dv1=1359.2, dv2=1100.0, isp1=226.2, isp2=295.1, h_apog=89.73)
if len(sys.argv) > 2:
    M.update(json.load(open(sys.argv[2], encoding='utf-8')))
m02 = M['mfl'] + M['ms2'] + M['mp2']
mf2 = M['mfl'] + M['ms2']
m01 = m02 + M['ms1'] + M['mp1']
mf1 = m01 - M['mp1']

C1, C1L = estil.ETAPA1, '#A9CBE8'
C2, C2L = estil.ETAPA2, '#F2B9A0'
CC = '#B9B9B9'
FS = 7          # mida de lletra dels rètols [pt]

fig = estil.plt.figure(figsize=(17.4 * estil.CM, 7.8 * estil.CM))
estil.aplica()
gs = fig.add_gridspec(1, 3, width_ratios=[1.0, 0.92, 1.0], wspace=0.22,
                      left=0.005, right=0.99, top=0.92, bottom=0.12)

# ---------------- (a) fases del vol -----------------
ax = fig.add_subplot(gs[0])
ax.set_title('(a) Fases del vol')
ax.set_xlim(-6.6, 11.8); ax.set_ylim(-0.9, 11.0); ax.axis('off')
ax.add_patch(Rectangle((-6.6, -0.9), 18.4, 0.9, color='#E3EEF7', lw=0))
ax.text(11.6, -0.6, 'mar', ha='right', fontsize=FS - 0.5, color='0.35')

p0, s1, s2 = np.array([0.6, 0.0]), np.array([1.2, 2.6]), np.array([2.0, 5.4])
xa, ya = 5.6, 9.6                                   # apogeu
a = (ya - s2[1]) / (xa - s2[0]) ** 2
x_imp = xa + np.sqrt(ya / a)                        # impacte (y = 0)
xb = np.linspace(s2[0], x_imp, 300)
yb = ya - a * (xb - xa) ** 2
hug = 8.4

ax.plot(*zip(p0, s1), color=C1, lw=3, solid_capstyle='butt')
ax.plot(*zip(s1, s2), color=C2, lw=3, solid_capstyle='butt')
ax.plot(xb, yb, 'k--', lw=0.9)
m = yb > hug
ax.plot(xb[m], yb[m], color=estil.LILA, lw=4, alpha=0.35, solid_capstyle='butt')
ax.plot([-6.4, 11.4], [hug, hug], ':', color=estil.LILA, lw=0.9)
ax.text(-6.4, hug + 0.25, r'$h_{\mu g} = 85$ km', ha='left', va='bottom', fontsize=FS, color=estil.LILA)
ax.text(xa, 6.0, 'microgravetat\n' + r'($t_{\mu g} \geq 60$ s)', ha='center', va='center',
        fontsize=FS - 0.5, color=estil.LILA)
ax.annotate('', xy=(xa, hug + 0.35), xytext=(xa, 6.6),
            arrowprops=dict(arrowstyle='->', color=estil.LILA, lw=0.6, shrinkA=0, shrinkB=0))
ax.plot(xa, ya, '*', ms=8, mfc=estil.GROC, mec='k', mew=0.5, zorder=6)
ax.text(xa, ya + 0.45, rf'Apogeu, {M["h_apog"]:.1f} km', ha='center', va='bottom', fontsize=FS)

# punts singulars: rètol a l'esquerra de la trajectòria
for p, txt in ((p0, 'Enlairament\n(El Arenosillo)'), (s1, 'Separació E1'),
               (s2, 'Apagada E2 i\nseparació càpsula')):
    ax.plot(*p, 'o', ms=4, mfc='w', mec='k', mew=0.7, zorder=5)
    ax.text(p[0] - 0.45, p[1] + (0.45 if p is p0 else 0.0), txt, fontsize=FS, ha='right', va='center')
ax.plot(x_imp, 0, 'v', ms=4, mfc='k', mec='k', zorder=5)

# trams propulsats: rètol a la dreta del tram
ax.text(1.35, 1.1, 'Etapa 1\n(sòlid)', color=C1, fontsize=FS, ha='left', va='center')
ax.text(2.05, 3.9, 'Etapa 2\n(líquid)', color=C2, fontsize=FS, ha='left', va='center')
ax.text(9.7, 2.6, 'Descens i\nparacaigudes', fontsize=FS, ha='right', va='center')

# ---------------- (b) vehicle i masses -----------------
ax = fig.add_subplot(gs[1])
ax.set_title('(b) Vehicle i masses')
ax.set_xlim(-3.6, 7.6); ax.set_ylim(-1.3, 11.3); ax.axis('off')
estil.plt.rcParams['hatch.linewidth'] = 0.4
x0, w, gap = 0.0, 2.0, 0.06
hs = dict(ms1=1.2, mp1=3.4, ms2=1.35, mp2=1.35, cap=1.5)
blocks = [('ms1', C1L, '////'), ('mp1', C1, None), ('ms2', C2L, '////'), ('mp2', C2, None), ('cap', CC, None)]
y, pos = 0.0, {}
ax.add_patch(Polygon([[x0 - 0.35, -0.5], [x0 + w + 0.35, -0.5], [x0 + w, 0], [x0, 0]], fc=C1L, ec='k', lw=0.6))
for name, col, hatch in blocks:
    ax.add_patch(Rectangle((x0, y), w, hs[name], fc=col, ec='k', hatch=hatch, lw=0.6))
    pos[name] = (y, y + hs[name])
    y += hs[name] + gap
ytop = y - gap + 1.3
ax.add_patch(Polygon([[x0, y - gap], [x0 + w, y - gap], [x0 + w / 2, ytop]], fc=CC, ec='k', lw=0.6))
mid = lambda n: sum(pos[n]) / 2

# masses de cada bloc, a la dreta
rets = (('cap', rf'Càpsula, $m_{{fl}}$ = {M["mfl"]:.1f} kg'),
        ('mp2', rf'$m_{{p,2}}$ = {M["mp2"]:.1f} kg'),
        ('ms2', rf'$m_{{s,2}}$ = {M["ms2"]:.1f} kg'),
        ('mp1', rf'$m_{{p,1}}$ = {M["mp1"]:.1f} kg'),
        ('ms1', rf'$m_{{s,1}}$ = {M["ms1"]:.1f} kg'))
for n, txt in rets:
    ax.plot([x0 + w, x0 + w + 0.35], [mid(n)] * 2, color='k', lw=0.5)
    ax.text(x0 + w + 0.45, mid(n), txt, fontsize=FS, ha='left', va='center')


def clau(x, ya_, yb_, col, txt):
    """Clau vertical a l'esquerra del vehicle, amb el text en vertical."""
    ax.plot([x + 0.15, x, x, x + 0.15], [ya_, ya_, yb_, yb_], color=col, lw=0.8)
    ax.text(x - 0.12, (ya_ + yb_) / 2, txt, color=col, fontsize=FS - 0.5, rotation=90,
            ha='right', va='center', multialignment='center')


clau(-0.3, pos['ms1'][0], pos['mp1'][1], C1, f'Etapa 1\n{M["ms1"] + M["mp1"]:.1f} kg')
clau(-0.3, pos['ms2'][0], pos['mp2'][1], C2, f'Etapa 2\n{M["ms2"] + M["mp2"]:.1f} kg')
clau(-1.55, pos['ms2'][0], ytop, 'k', rf'$m_{{u,1}} = m_{{0,2}}$' + f'\n{m02:.1f} kg')
clau(-2.8, -0.5, ytop, 'k', rf'$m_{{0,1}}$ = {m01:.1f} kg')
ax.legend(handles=[Rectangle((0, 0), 1, 1, fc='w', ec='k', lw=0.5, hatch='////', label='estructura'),
                   Rectangle((0, 0), 1, 1, fc='0.55', ec='k', lw=0.5, label='propergol')],
          loc='lower right', bbox_to_anchor=(1.0, -0.02), fontsize=FS - 0.5, frameon=False,
          handlelength=1.2, handleheight=1.0, borderaxespad=0.1)

# ---------------- (c) evolució de la massa -----------------
ax = fig.add_subplot(gs[2])
ax.set_title('(c) Evolució de la massa en vol')
labs = ['Enlai-\nrament', 'Apagada\nE1', 'Encesa\nE2', 'Apagada\nE2', 'Càpsula\nsola']
vals = [m01, mf1, m02, mf2, M['mfl']]
cols = [C1, C1, C2, C2, CC]
bars = ax.bar(range(5), vals, color=cols, ec='k', lw=0.5, width=0.62)
ax.set_xticks(range(5)); ax.set_xticklabels(labs, fontsize=FS - 1)
ax.tick_params(axis='x', length=0)
ytop_c = np.ceil(m01 * 1.32 / 50) * 50
for b, v in zip(bars, vals):
    ax.text(b.get_x() + b.get_width() / 2, v + 0.015 * ytop_c, f'{v:.1f}', ha='center', va='bottom', fontsize=FS)
ax.set_ylabel('Massa total [kg]')
ax.set_ylim(0, ytop_c)
ax.grid(axis='x', visible=False); ax.set_axisbelow(True)
R1, R2 = m01 / mf1, m02 / mf2
ax.text(0.97, 0.96, rf'$\Delta v_1 = {M["dv1"]:.0f}$ m/s, $R_1 = {R1:.3f}$' + '\n'
        + rf'$\Delta v_2 = {M["dv2"]:.0f}$ m/s, $R_2 = {R2:.3f}$', transform=ax.transAxes,
        ha='right', va='top', fontsize=FS, bbox=dict(fc='w', ec='0.75', lw=0.5))

estil.desa(fig, sys.argv[1])
