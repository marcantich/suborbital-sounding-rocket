"""Phase P4 (iteration 0): top-down two-stage sizing, as described in section 7.4 of the report.

Validates the published table (Delta v_ideal = 1970 m/s) and recomputes with the current
Delta v_ideal of section 7.1 (2193.6 m/s). Optionally regenerates fig_repartiment_dv.pdf.
"""
import sys
from math import exp
import numpy as np

G0 = 9.80665


def size(dv_tot, dv2, isp=(240.0, 250.0), eps=(0.15, 0.30), mfl=60.0):
    out = {}
    mu = mfl
    for i, dvi in ((2, dv2), (1, dv_tot - dv2)):
        R = exp(dvi / (isp[i - 1] * G0))
        lam = (1 - R * eps[i - 1]) / (R - 1)
        if lam <= 0:
            return None
        sp = mu / lam
        mp = (1 - eps[i - 1]) * sp
        ms = sp - mp
        m0 = mu + sp
        mf = mu + ms
        out[i] = dict(dv=dvi, R=R, lam=lam, mu=mu, mp=mp, ms=ms, m0=m0, mf=mf, F=10 * G0 * mf / 1000,
                      tb=mp * isp[i - 1] * G0 / (10 * G0 * mf))
        mu = m0
    return out


def table(dv_tot, dv2, **kw):
    r = size(dv_tot, dv2, **kw)
    print(f'--- Delta v_ideal = {dv_tot} m/s, dv2 = {dv2} m/s')
    for k in ('dv', 'R', 'lam', 'mu', 'mp', 'ms', 'm0', 'mf', 'F', 'tb'):
        print(f'  {k:4s}  E1 = {r[1][k]:8.3f}   E2 = {r[2][k]:8.3f}')
    m_mean = [(r[i]['m0'] + r[i]['mf']) / 2 for i in (1, 2)]
    print(f'  m0 total = {r[1]["m0"]:.1f} kg, mp total = {r[1]["mp"] + r[2]["mp"]:.1f} kg, '
          f'capsula/m0 = {100 * 60 / r[1]["m0"]:.1f} %, massa mitjana E1/E2 = {m_mean[0]:.0f}/{m_mean[1]:.0f} kg')
    return r


def sweep(dv_tot, **kw):
    dv2 = np.arange(150, 1350.1, 5.0)
    m0 = np.array([size(dv_tot, x, **kw)[1]['m0'] for x in dv2])
    i = int(np.argmin(m0))
    return dv2, m0, dv2[i], m0[i]


if __name__ == '__main__':
    table(1970, 700)                      # validation of the published table
    _, _, x, m = sweep(1970)
    print(f'  [1970] minim: dv2 = {x:.0f} m/s, m0 = {m:.1f} kg')

    DV = 2193.6
    r = table(DV, 700)
    dv2, m0, xmin, mmin = sweep(DV)
    print(f'  [{DV}] minim: dv2 = {xmin:.0f} m/s, m0 = {mmin:.1f} kg; penalitzacio 700: '
          f'{r[1]["m0"] - mmin:.1f} kg ({100 * (r[1]["m0"] - mmin) / mmin:.1f} %)')
    band = m0[(dv2 >= 600) & (dv2 <= 800)]
    print(f'  rang 600-800: +{band.min() - mmin:.1f} a +{band.max() - mmin:.1f} kg')
    print('--- sensibilitat (dv2 = 700)')
    base = r[1]['m0']
    for lab, kw, dvt in (('eps 0.20/0.40', dict(eps=(0.20, 0.40)), DV), ('Isp1 220', dict(isp=(220, 250)), DV),
                         ('dv 2300', {}, 2300.0), ('mfl 45', dict(mfl=45.0), DV), ('mfl 75', dict(mfl=75.0), DV)):
        v = size(dvt, 700, **kw)[1]['m0']
        print(f'  {lab:14s} m0 = {v:6.1f}  ({100 * (v - base) / base:+.1f} %)')

    if len(sys.argv) > 1:   # figure for the report, with the common project style (estil.py)
        import estil
        fig, ax = estil.figura(13, 7)
        ax.axvspan(600, 800, color=estil.LIMIT, alpha=0.08, lw=0)
        ax.plot(dv2, m0, 'k-', lw=1.3)
        ax.plot(xmin, mmin, 'o', ms=6, mfc=estil.GROC, mec='k',
                label=rf'Mínim: $\Delta v_2 = {xmin:.0f}$ m/s, $m_{{0,1}} = {mmin:.1f}$ kg')
        ax.plot(700, r[1]['m0'], '*', ms=10, mfc=estil.LIMIT, mec='k',
                label=rf'Adoptat: $\Delta v_2 = 700$ m/s, $m_{{0,1}} = {r[1]["m0"]:.1f}$ kg')
        ax.set_xlim(100, 1350)
        ax.set_ylim(np.floor(mmin / 5) * 5 - 5, np.floor(mmin / 5) * 5 + 30)
        ax.set_xlabel(r"$\Delta v_2$ assignat a l'etapa 2 [m/s] \quad ($\Delta v_1 = \Delta v_{\mathrm{ideal}} - \Delta v_2$)")
        ax.set_ylabel(r"Massa a l'enlairament $m_{0,1}$ [kg]")
        ax.legend(loc='upper left')
        estil.desa(fig, sys.argv[1])
