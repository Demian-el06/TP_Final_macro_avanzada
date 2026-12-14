%% =====================================================================
%  EXPORTAR FIGURAS EN PDF
%  Genera las 9 figuras del trabajo como PDF vectorial en figuras/pdf/,
%  a partir de las simulaciones guardadas en resultados/simulaciones.mat.
%
%  Si las simulaciones no existen todavia, primero hay que correr main.m
%  (que al final llama a este script).
%  =====================================================================

raiz_pdf = fileparts(mfilename('fullpath'));
addpath(fullfile(raiz_pdf, 'codigos'));
archivo_sim = fullfile(raiz_pdf, 'resultados', 'simulaciones.mat');
if exist(archivo_sim, 'file') ~= 2
    error('No se encontro %s. Corre primero main.m.', archivo_sim);
end

dir_pdf = fullfile(raiz_pdf, 'figuras', 'pdf');
if exist(dir_pdf, 'dir') ~= 7, mkdir(dir_pdf); end

sim = load(archivo_sim);
fprintf('Figuras en PDF...\n');
graficar_todo(sim.D, dir_pdf, '.pdf');
fprintf('Figuras PDF guardadas en %s\n', dir_pdf);
