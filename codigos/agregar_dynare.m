function agregar_dynare()
% AGREGAR_DYNARE  Busca Dynare y lo agrega al path si no está.
%
% Si dynare.m ya está en el path no hace nada. Si no, busca en las
% carpetas de instalación habituales (Windows, macOS y Linux) y agrega
% la versión más reciente que encuentre. Si no encuentra ninguna, da un
% error con instrucciones.

if exist('dynare', 'file') == 2
    return
end

candidatos = {};

if ispc
    % Instalador oficial de Windows: C:\dynare\<versión>\matlab
    raices = {'C:\dynare', 'D:\dynare', fullfile(getenv('ProgramFiles'), 'dynare')};
    for k = 1:numel(raices)
        candidatos = [candidatos, versiones_en(raices{k})]; %#ok<AGROW>
    end
elseif ismac
    % Instalador oficial de macOS: /Applications/Dynare/<versión>/matlab
    candidatos = [versiones_en('/Applications/Dynare'), ...
                  versiones_en(fullfile(getenv('HOME'), 'Applications', 'Dynare'))];
else
    % Paquetes de Linux y compilaciones locales
    candidatos = {'/usr/lib/dynare/matlab', '/usr/share/dynare/matlab', ...
                  '/usr/local/lib/dynare/matlab', ...
                  fullfile(getenv('HOME'), 'dynare', 'matlab')};
end

for k = 1:numel(candidatos)
    if exist(fullfile(candidatos{k}, 'dynare.m'), 'file') == 2
        addpath(candidatos{k});
        fprintf('Dynare agregado al path desde: %s\n', candidatos{k});
        return
    end
end

error(['No se encontró Dynare. Instalalo desde https://www.dynare.org/download/ ', ...
       'o agregalo al path antes de correr main.m, por ejemplo:\n', ...
       '   addpath(''C:\\dynare\\6.4\\matlab'')']);
end

% ---------------------------------------------------------------------
function rutas = versiones_en(raiz)
% Devuelve las carpetas <raiz>/<versión>/matlab, de la más nueva a la más vieja.
rutas = {};
if exist(raiz, 'dir') ~= 7
    return
end
d = dir(raiz);
d = d([d.isdir]);
nombres = {d.name};
nombres = nombres(~ismember(nombres, {'.', '..'}));
if isempty(nombres)
    return
end
% Ordena por número de versión (ej. 7.2 > 6.10 > 6.4)
claves = zeros(numel(nombres), 1);
for k = 1:numel(nombres)
    partes = sscanf(strrep(nombres{k}, '-', '.'), '%d.%d.%d');
    partes = [partes(:); zeros(3, 1)];
    claves(k) = partes(1)*1e6 + partes(2)*1e3 + partes(3);
end
[~, orden] = sort(claves, 'descend');
nombres = nombres(orden);
rutas = cellfun(@(n) fullfile(raiz, n, 'matlab'), nombres, 'UniformOutput', false);
end
