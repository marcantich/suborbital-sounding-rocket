function s = a_latex(s)
% A_LATEX  Converteix una etiqueta escrita per a l'intèrpret 'tex' de MATLAB (o amb caràcters UTF-8)
% a una cadena vàlida per a l'intèrpret 'latex' (el que fa servir estil_figura.m).
%   - Accents i caràcters especials (à, é, ç, l·l, °, µ, ε, Δ...) -> ordres LaTeX
%   - Paraules amb subíndexs, superíndexs o lletres gregues (P_c, h_{\mu g}, \Delta v, 10^{-3}) -> mode matemàtic
%   - %, &, #, <, > -> escapats
% Accepta char, string o cel·les (cada element es converteix per separat).
if iscell(s), s = cellfun(@a_latex, s, 'UniformOutput', false); return, end
if isstring(s), s = char(s); end
if isempty(s), return, end
if size(s, 1) > 1, s = a_latex(cellstr(s)); return, end
if any(s == newline), s = a_latex(strsplit(s, newline)); return, end

if contains(s, '$')                       % ja és LaTeX: només els accents fora del mode matemàtic
    parts = strsplit(s, '$');
    for k = 1:2:numel(parts), parts{k} = text_latex(parts{k}); end
    s = strjoin(parts, '$');
    return
end

% Tokens separats per espais fora de claus
tok = {};  depth = 0;  ini = 1;
for k = 1:numel(s)
    switch s(k)
        case '{', depth = depth + 1;
        case '}', depth = max(depth - 1, 0);
        case ' '
            if depth == 0, tok{end+1} = s(ini:k-1); ini = k + 1; end %#ok<AGROW>
    end
end
tok{end+1} = s(ini:end);

es_mat = cellfun(@(t) ~isempty(regexp(t, '[_^]|\\[a-zA-Z]+', 'once')), tok);
% Una lletra sola abans de les unitats és una magnitud: "F [kN]", "t [s]" -> $F$ [kN]
for k = 1:numel(tok)-1
    if ~isempty(regexp(tok{k}, '^[A-Za-z]$', 'once')) && startsWith(tok{k+1}, '['), es_mat(k) = true; end
end
% "\Delta v", "\epsilon =": una paraula curta just després d'una lletra grega sola va amb ella
for k = 2:numel(tok)
    if es_mat(k-1) && ~es_mat(k) && ~isempty(regexp(tok{k-1}, '^\\[a-zA-Z]+$', 'once')) ...
            && ~isempty(regexp(tok{k}, '^[A-Za-z0-9][,.:;)]*$', 'once'))
        es_mat(k) = true;
    end
end

out = cell(size(tok));
k = 1;
while k <= numel(tok)
    if ~es_mat(k)
        out{k} = text_latex(tok{k});  k = k + 1;  continue
    end
    j = k;                                         % uneix paraules matemàtiques seguides
    while j < numel(tok) && es_mat(j+1), j = j + 1; end
    bloc = strjoin(tok(k:j), ' ');
    % Puntuació i parèntesis exteriors fora del mode matemàtic
    [pre, bloc] = treu(bloc, '^[(\[]+');
    [post, bloc] = treu(bloc, '[)\],.:;]+$');
    out{k} = [text_latex(pre) '$' mat_latex(bloc) '$' text_latex(post)];
    for q = k+1:j, out{q} = ''; end
    k = j + 1;
end
out = out(~cellfun(@isempty, out) | [true, false(1, numel(out)-1)]);
s = strjoin(out, ' ');
s = regexprep(s, '\s+', ' ');
end

function [a, b] = treu(b, pat)
[a, i] = regexp(b, pat, 'match', 'once', 'start');
if isempty(a), a = ''; return, end
if i == 1, b = b(numel(a)+1:end); else, b = b(1:i-1); end
end

function m = mat_latex(m)
% Contingut d'un bloc matemàtic: unitats i subíndexs de més d'una lletra en romana
m = strrep(m, '\bf', '');  m = strrep(m, '\it', '');  m = strrep(m, '\rm', '');
m = strrep(m, '\epsilon', '\varepsilon');
m = strrep(m, '%', '\%');
m = regexprep(m, '([_^])\{([A-Za-z]{2,}[A-Za-z ,]*)\}', '$1{\\mathrm{$2}}');    % I_{sp} -> I_{\mathrm{sp}}
m = regexprep(m, '\\mug(?![a-zA-Z])', '\\mu g');
m = regexprep(m, '\\(Delta|alpha|beta|gamma|sigma|lambda|rho|chi|psi|theta|phi)(?=[a-z])', '\\$1 ');   % \Deltah
m = regexprep(m, '(?<![\\a-zA-Z])(sin|cos|tan|ln|exp)(?=\\|\s|\()', '\\$1 ');                       % sin\alpha
m = regexprep(m, '\\mu g', '\\mu\\mathrm{g}');
m = regexprep(m, '\[([^\]]*)\]', '[\\mathrm{$1}]');                              % [kg/m^3]
m = regexprep(m, '(?<![\\A-Za-z])(km|kg|kN|kPa|MPa|mm|cm|ms|deg)(?![A-Za-z])', '\\mathrm{$1}');
p = strsplit(m, ' ');  m = p{1};                     % "\Delta v": sense espai; la resta, espai fi
for k = 2:numel(p)
    if ~isempty(regexp(m, '\\[a-zA-Z]+$', 'once')), m = [m ' ' p{k}]; else, m = [m '\,' p{k}]; end %#ok<AGROW>
end
m = strrep(mat_utf(m), '$', '');
end

function t = text_latex(t)
% Text normal: caràcters especials i accents
t = strrep(t, '\', '\textbackslash ');
t = strrep(t, '%', '\%');  t = strrep(t, '&', '\&');  t = strrep(t, '#', '\#');
t = strrep(t, '<', '$<$');  t = strrep(t, '>', '$>$');
t = strrep(t, '_', '\_');  t = strrep(t, '^', '\^{}');
t = mat_utf(t);
end

function t = mat_utf(t)
r = {'à','\`a'; 'è','\`e'; 'é','\''e'; 'í','\''i'; 'ï','\"i'; 'ò','\`o'; 'ó','\''o'; 'ú','\''u'; 'ü','\"u';
     'À','\`A'; 'È','\`E'; 'É','\''E'; 'Í','\''I'; 'Ò','\`O'; 'Ó','\''O'; 'Ú','\''U'; 'ç','\c{c}'; 'Ç','\c{C}';
     'ñ','\~n'; 'á','\''a'; '·','$\cdot$'; '°','$^\circ$'; 'º','$^\circ$'; 'µ','$\mu$'; 'μ','$\mu$';
     'ε','$\varepsilon$'; 'Δ','$\Delta$'; 'σ','$\sigma$'; 'α','$\alpha$'; 'β','$\beta$'; 'γ','$\gamma$';
     'λ','$\lambda$'; 'ρ','$\rho$'; '≤','$\leq$'; '≥','$\geq$'; '×','$\times$'; '±','$\pm$';
     '→','$\rightarrow$'; '–','--'; '—','---'; '’',''''; '²','$^2$'; '³','$^3$'; '≈','$\approx$'};
for k = 1:size(r, 1), t = strrep(t, r{k,1}, r{k,2}); end
t = strrep(t, '$$', '');                          % dos símbols matemàtics seguits
end
