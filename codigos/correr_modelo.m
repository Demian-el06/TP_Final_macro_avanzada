function res = correr_modelo(exper, dir_codigos, dir_resultados, mostrar_dynare)
% CORRER_MODELO  Corre un experimento de modelo_fiscal.mod y guarda los resultados.
%
%   exper          : estructura con campos
%                      etiqueta    - nombre del archivo de resultados
%                      descripcion - texto para la consola
%                      tipo        - 'irf' (stoch_simul) o 'pf' (previsión perfecta)
%                      flags       - celda con las opciones -D del macroprocesador
%   dir_codigos    : carpeta donde está modelo_fiscal.mod
%   dir_resultados : carpeta donde se guarda <etiqueta>.mat
%   mostrar_dynare : true para ver la salida completa de Dynare

if nargin < 4
    mostrar_dynare = false;
end

global M_ oo_

dir_inicial = pwd;
cd(dir_codigos);
args = [{'modelo_fiscal.mod'}, exper.flags, {'noclearall', 'nolog', 'nograph'}];

% Borra los archivos que generó la corrida anterior. Como cada corrida
% reescribe los mismos archivos, MATLAB/Octave podrían usar la versión
% guardada en memoria del modelo anterior.
for carpeta = {'+modelo_fiscal', 'modelo_fiscal'}
    if exist(fullfile(dir_codigos, carpeta{1}), 'dir') == 7
        rmdir(fullfile(dir_codigos, carpeta{1}), 's');
    end
end
clear functions %#ok<CLFUNC>
rehash

try
    if mostrar_dynare
        dynare(args{:});
    else
        evalc('dynare(args{:})');
    end
catch err
    cd(dir_inicial);
    error('Falló el experimento "%s" (%s):\n%s\nVolvé a correr con mostrar_dynare = true para ver la salida de Dynare.', ...
          exper.etiqueta, strjoin(exper.flags, ' '), err.message);
end
cd(dir_inicial);

% ------------------------- Guardar resultados -------------------------
res             = struct();
res.etiqueta    = exper.etiqueta;
res.descripcion = exper.descripcion;
res.tipo        = exper.tipo;
res.flags       = exper.flags;
res.endo_names  = nombres_celda(M_.endo_names);
res.param_names = nombres_celda(M_.param_names);
res.params      = M_.params;
res.ss          = oo_.steady_state;
if strcmp(exper.tipo, 'irf')
    res.irfs = oo_.irfs;
else
    res.sim     = oo_.endo_simul;
    res.max_lag = M_.maximum_lag;
end

archivo = fullfile(dir_resultados, [exper.etiqueta, '.mat']);
save(archivo, 'res', '-v7');
end

% ---------------------------------------------------------------------
function c = nombres_celda(x)
% Dynare guarda los nombres como celda (versiones nuevas) o como char.
if iscell(x)
    c = x(:);
else
    c = cellstr(x);
end
end
