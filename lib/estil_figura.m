function estil_figura(f, ample, alt, fitxer, opc)
% ESTIL_FIGURA  Estil únic de les figures del projecte i exportació a la mida final de l'informe.
%
%   estil_figura(f, ample, alt)            només aplica l'estil (cm)
%   estil_figura(f, ample, alt, fitxer)    i l'exporta (.pdf vectorial o .png a 300 dpi)
%   opc.titols : 'auto' (defecte) | 'panells' | 'cap' | 'manté'
%                'auto': amb un sol eix s'esborra el títol (el dona el peu de figura de l'informe);
%                amb diversos eixos, cada títol passa a ser "(a) títol", "(b) títol"...
%
% Norma (vegeu l'annex de codis de l'informe):
%   - mida final: 17.4 cm (amplada del text) o 13 cm; s'inclou a l'informe sense reescalar
%   - tipografia LaTeX (Computer Modern): números 8 pt, etiquetes i títols 9 pt, llegenda 8 pt
%   - línies: 0.75-1.5 pt; reixeta gris clara; caixa completa; fons blanc
%   - colors fixos: etapa 1 blau, etapa 2 taronja, càpsula negre (vegeu colors_projecte.m)
if nargin < 4, fitxer = ''; end
if nargin < 5, opc = struct; end
if ~isfield(opc, 'titols'), opc.titols = 'auto'; end
FS = 8;  FSL = 9;

set(f, 'Color', 'w', 'Units', 'centimeters');
p = get(f, 'Position');  set(f, 'Position', [p(1:2) ample alt]);

% Títols de figura (tiledlayout / sgtitle): fora, el títol és el peu de figura
tl = findall(f, 'Type', 'tiledlayout');
for k = 1:numel(tl)
    if ~strcmp(opc.titols, 'manté'), tl(k).Title.String = ''; end
    tl(k).Padding = 'compact';
end
delete(findall(f, 'Type', 'subplottext'));

ax = findall(f, 'Type', 'axes');
gx = findall(f, 'Type', 'geoaxes');
% Ordre de lectura (de dalt a baix i d'esquerra a dreta) per a les lletres dels panells
if ~isempty(ax)
    set(ax, 'Units', 'normalized');
    pos = get(ax, 'Position');  if iscell(pos), pos = cell2mat(pos); end
    [~, ord] = sortrows([-round(pos(:,2) + pos(:,4), 2), round(pos(:,1), 2)]);
    ax = ax(ord);
end
n_pan = numel(ax) + numel(gx);
modo = opc.titols;
if strcmp(modo, 'auto'), if n_pan > 1, modo = 'panells'; else, modo = 'cap'; end, end

lletra = 'abcdefghijklmnop';  ip = 0;
for k = 1:numel(ax)
    a = ax(k);
    set(a, 'FontSize', FS, 'FontName', 'Helvetica', 'TickLabelInterpreter', 'latex', ...
           'LabelFontSizeMultiplier', FSL/FS, 'TitleFontSizeMultiplier', FSL/FS, 'TitleFontWeight', 'normal', ...
           'LineWidth', 0.5, 'Box', 'on', 'Layer', 'top', 'TickDir', 'in', 'TickLength', [0.012 0.012], ...
           'GridColor', [0.15 0.15 0.15], 'GridAlpha', 0.12, 'MinorGridAlpha', 0.06, 'XColor', [0.1 0.1 0.1]);
    if ~strcmp(a.YAxisLocation, 'right') && numel(a.YAxis) == 1, a.YColor = [0.1 0.1 0.1]; end
    estil_text(a.XLabel);  estil_text(a.YLabel);
    for y = 1:numel(a.YAxis), estil_text(a.YAxis(y).Label); end
    if isprop(a, 'ZLabel'), estil_text(a.ZLabel); end
    % Títol
    t = a.Title;
    switch modo
        case 'cap'
            t.String = '';
        case 'panells'
            ip = ip + 1;
            s = t.String;  if ~iscell(s), s = cellstr(s); end        % títols de diverses línies: es manté
            if isempty(s), s = {''}; end
            if ~isempty(regexp(s{1}, '^\s*\([a-z]\)', 'once'))       % ja porta la lletra del panell
                s{1} = strtrim(s{1});
            elseif isempty(strtrim(s{1})), s{1} = ['(' lletra(ip) ')'];
            else, s{1} = ['(' lletra(ip) ') ' s{1}]; end
            if numel(s) == 1, t.String = s{1}; else, t.String = s; end
            t.HorizontalAlignment = 'left';
            t.Units = 'normalized';  t.Position(1) = 0;
    end
    estil_text(t);  t.FontWeight = 'normal';
end
for k = 1:numel(gx)
    set(gx(k), 'FontSize', FS, 'LineWidth', 0.5);
    if strcmp(modo, 'cap'), gx(k).Title.String = ''; end
end

% Objectes gràfics
for h = findall(f, 'Type', 'line')'
    lw = h.LineWidth;  h.LineWidth = min(max(0.6*lw + 0.4, 0.75), 1.5);
    if ~strcmp(h.Marker, 'none'), h.MarkerSize = max(3, min(0.7*h.MarkerSize, 9)); end
end
for h = [findall(f, 'Type', 'constantline'); findall(f, 'Type', 'errorbar'); findall(f, 'Type', 'stair')]'
    h.LineWidth = min(max(0.6*h.LineWidth + 0.4, 0.75), 1.5);
    if isprop(h, 'FontSize'), h.FontSize = FS; end
    if isprop(h, 'Interpreter') && strcmp(h.Interpreter, 'tex') && ~isempty(h.Label)
        nou = a_latex(h.Label);  if valid_latex(nou), h.Label = nou;  h.Interpreter = 'latex'; end
    end
end
for h = findall(f, 'Type', 'scatter')'
    h.SizeData = max(6, 0.5*h.SizeData);
end
for h = findall(f, 'Type', 'text')'
    if isempty(h.String), continue, end
    estil_text(h);  if h.FontSize > FS || h.FontSize < 6.5, h.FontSize = FS; end
end
for h = findall(f, 'Type', 'legend')'
    if ~isempty(h.Title) && ~isempty(h.Title.String), estil_text(h.Title); end
    s = a_latex(h.String);  h.FontSize = FS;
    if all(cellfun(@valid_latex, s)), h.Interpreter = 'latex';  h.String = s;
    else, fprintf('estil_figura: llegenda sense convertir a LaTeX\n'); end
    h.Box = 'on';  h.EdgeColor = [0.75 0.75 0.75];  h.LineWidth = 0.5;  h.ItemTokenSize = [18 10];
end
for h = findall(f, 'Type', 'colorbar')'
    h.FontSize = FS;  h.TickLabelInterpreter = 'latex';  estil_text(h.Label);
end

if ~isempty(fitxer)
    d = fileparts(fitxer);  if ~isempty(d) && ~exist(d, 'dir'), mkdir(d); end
    drawnow;
    [~, ~, ext] = fileparts(fitxer);
    if strcmpi(ext, '.pdf') && isfield(opc, 'imatge') && opc.imatge      % moltes línies: PDF rasteritzat
        exportgraphics(f, fitxer, 'ContentType', 'image', 'Resolution', 400, 'BackgroundColor', 'white');
    elseif strcmpi(ext, '.pdf')
        exportgraphics(f, fitxer, 'ContentType', 'vector', 'BackgroundColor', 'white');
    else
        exportgraphics(f, fitxer, 'Resolution', 300, 'BackgroundColor', 'white');
    end
end
end

function estil_text(h)
% Text amb l'intèrpret LaTeX; si la conversió no és vàlida, es manté l'intèrpret tex
if isempty(h) || ~isprop(h, 'String'), return, end
s = h.String;
if isempty(s), return, end
if strcmp(h.Interpreter, 'latex')               % ja és LaTeX: només cal treure els accents UTF-8 (fora de $...$)
    h.String = accents_latex(s);  return
end
if strcmp(h.Interpreter, 'none'), s = strrep(strrep(s, '_', '\_'), '^', '\^'); end
nou = a_latex(s);
if ~valid_latex(nou), h.Interpreter = 'tex'; fprintf('estil_figura: text sense convertir a LaTeX: %s\n', strjoin(cellstr(s), ' | ')); return, end
h.String = nou;  h.Interpreter = 'latex';
end

function s = accents_latex(s)
% Accents i caràcters catalans en mode text de LaTeX (l'intèrpret LaTeX de MATLAB no admet UTF-8)
de = {'à','è','é','í','ò','ó','ú','ï','ü','ç','À','È','É','Í','Ò','Ó','Ú','Ç','·'};
a  = {'\`a','\`e','\''e','\''{\i}','\`o','\''o','\''u','\"{\i}','\"u','\c{c}','\`A','\`E','\''E','\''I','\`O','\''O','\''U','\c{C}','$\cdot$'};
s = cellstr(s);
for k = 1:numel(de), s = strrep(s, de{k}, a{k}); end
if numel(s) == 1, s = s{1}; end
end

function ok = valid_latex(s)
% Comprova la cadena en una figura a part (una cadena invàlida en una figura fa fallar totes les altres)
persistent fp tp
if isempty(fp) || ~isvalid(fp)
    fp = figure('Visible', 'off', 'HandleVisibility', 'off');  ap = axes(fp);
    tp = text(ap, 0, 0, '', 'Interpreter', 'latex');
end
lastwarn('');  tp.String = s;  drawnow;
msg = lastwarn;  ok = ~contains(msg, 'interpreter syntax');
tp.String = '';
end
