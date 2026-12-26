"""Estil únic de les figures de Python del projecte (el mateix que lib/estil_figura.m de MATLAB).

- Mida final de la figura: 17.4 cm (amplada del text de l'informe) o 13 cm; s'inclou sense reescalar.
- Tipografia LaTeX (Latin Modern): números 8 pt, etiquetes 9 pt, llegenda 8 pt.
- Línies 0.75-1.5 pt, reixeta gris clara, caixa completa, fons blanc.
- Colors fixos: etapa 1 blau, etapa 2 taronja, càpsula negre (mateixos que MATLAB).
"""
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt

CM = 1 / 2.54
BLAU, TARONJA, GROC, LILA, VERD, CEL = '#0072BD', '#D95319', '#EDB120', '#7E2F8E', '#77AC30', '#4DBEEE'
ETAPA1, ETAPA2, CAPSULA = BLAU, TARONJA, 'k'
LIMIT = '#CC1A1A'          # límits de requisits (discontinu)
REF = '0.45'               # línies de referència (gris)


def aplica():
    plt.rcParams.update({
        'text.usetex': True,
        'text.latex.preamble': r'\usepackage[utf8]{inputenc}\usepackage[T1]{fontenc}\usepackage{lmodern}'
                               r'\usepackage{amsmath}\usepackage{textcomp}',
        'font.family': 'serif', 'font.size': 8,
        'axes.labelsize': 9, 'axes.titlesize': 9, 'axes.titlelocation': 'left', 'axes.titleweight': 'normal',
        'xtick.labelsize': 8, 'ytick.labelsize': 8, 'legend.fontsize': 8,
        'axes.linewidth': 0.5, 'lines.linewidth': 1.2, 'lines.markersize': 4,
        'axes.grid': True, 'grid.color': '0.15', 'grid.alpha': 0.12, 'grid.linewidth': 0.5,
        'xtick.direction': 'in', 'ytick.direction': 'in', 'xtick.top': True, 'ytick.right': True,
        'xtick.major.width': 0.5, 'ytick.major.width': 0.5,
        'legend.frameon': True, 'legend.edgecolor': '0.75', 'legend.framealpha': 1, 'legend.fancybox': False,
        'axes.prop_cycle': matplotlib.cycler(color=[BLAU, TARONJA, GROC, LILA, VERD, CEL, '#A2142F']),
        'figure.dpi': 150, 'savefig.dpi': 300, 'savefig.facecolor': 'white',
    })


def figura(ample_cm=17.4, alt_cm=7.0, **kw):
    aplica()
    return plt.subplots(figsize=(ample_cm * CM, alt_cm * CM), constrained_layout=True, **kw)


def desa(fig, fitxer):
    fig.savefig(fitxer)
    print('figura ->', fitxer)
