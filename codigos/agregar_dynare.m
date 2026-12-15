function agregar_dynare()
% Agrega Dynare al path si no esta. Busca en la carpeta de instalacion
% por defecto (C:\dynare\<version>\matlab en Windows) y usa la ultima version.

if exist('dynare', 'file') == 2
    return
end

if ispc
    raiz = 'C:\dynare';
elseif ismac
    raiz = '/Applications/Dynare';
else
    raiz = '/usr/lib/dynare';
end

rutas = {};
if exist(raiz, 'dir') == 7
    d = dir(raiz);
    d = d([d.isdir] & ~ismember({d.name}, {'.', '..'}));
    for k = 1:numel(d)
        rutas{end+1} = fullfile(raiz, d(k).name, 'matlab'); %#ok<AGROW>
    end
    rutas = fliplr(sort(rutas));
end
rutas{end+1} = fullfile(raiz, 'matlab');

for k = 1:numel(rutas)
    if exist(fullfile(rutas{k}, 'dynare.m'), 'file') == 2
        addpath(rutas{k});
        return
    end
end

error('No se encontro Dynare. Agregarlo al path, por ejemplo: addpath(''C:\\dynare\\6.4\\matlab'')');
end
