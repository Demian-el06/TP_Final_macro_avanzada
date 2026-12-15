% Exporta las figuras en PDF (figuras/pdf) a partir de resultados/simulaciones.mat.
% Hay que correr main.m antes. Si algun PDF esta abierto, cerrarlo primero.

raiz_pdf = fileparts(mfilename('fullpath'));
addpath(fullfile(raiz_pdf, 'codigos'));
archivo_sim = fullfile(raiz_pdf, 'resultados', 'simulaciones.mat');
if exist(archivo_sim, 'file') ~= 2
    error('No se encontro %s. Corre primero main.m.', archivo_sim);
end

dir_pdf = fullfile(raiz_pdf, 'figuras', 'pdf');
if exist(dir_pdf, 'dir') ~= 7, mkdir(dir_pdf); end

sim = load(archivo_sim);
inicio_pdf = now;
fprintf('Figuras en PDF...\n');
graficar_todo(sim.D, dir_pdf, '.pdf');

% chequeo de que se hayan sobrescrito todos
lista_pdf = dir(fullfile(dir_pdf, '*.pdf'));
sin_actualizar = {};
for k = 1:numel(lista_pdf)
    if lista_pdf(k).datenum < inicio_pdf - 1/86400
        sin_actualizar{end + 1} = lista_pdf(k).name; %#ok<SAGROW>
    end
end
if isempty(sin_actualizar)
    fprintf('Figuras PDF guardadas en %s\n', dir_pdf);
else
    fprintf('ATENCION: no se actualizaron estos PDF:\n');
    fprintf('  %s\n', sin_actualizar{:});
    fprintf('Revisa los mensajes de arriba y cerra los PDF que esten abiertos.\n');
end
