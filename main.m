%% =====================================================================
%  TP final - Macroeconomía Avanzada (Maestría en Economía, UNLP)
%  RBC con gasto público, inversión pública productiva, deuda y
%  rezagos de implementación.
%
%  Este script corre TODO el trabajo:
%    1. Agrega Dynare al path (si no está).
%    2. Corre los experimentos de modelo_fiscal.mod y guarda los
%       resultados en resultados/*.mat.
%    3. Calcula la tabla de multiplicadores (resultados/multiplicadores.csv).
%    4. Genera las figuras en PDF (figuras/*.pdf) con exportar_figuras.m.
%
%  Uso: abrir MATLAB u Octave en cualquier carpeta y correr este archivo
%  (botón Run, o escribir "run main.m" con la ruta completa). No hace
%  falta cambiar ninguna ruta.
%  =====================================================================

clear; close all; clc;

% Opciones
mostrar_dynare = false;   % true: muestra la salida completa de Dynare

% ----------------------------- Rutas ----------------------------------
raiz           = fileparts(mfilename('fullpath'));
dir_codigos    = fullfile(raiz, 'codigos');
dir_resultados = fullfile(raiz, 'resultados');
dir_figuras    = fullfile(raiz, 'figuras');
if exist(dir_resultados, 'dir') ~= 7, mkdir(dir_resultados); end
if exist(dir_figuras, 'dir') ~= 7,    mkdir(dir_figuras);    end
addpath(dir_codigos);

% ----------------------------- Dynare ---------------------------------
agregar_dynare();

% -------------------------- Experimentos ------------------------------
lista_E = lista_experimentos();
fprintf('\nCorriendo %d experimentos...\n', numel(lista_E));
t0 = tic;
for k_exp = 1:numel(lista_E)
    fprintf('  [%2d/%2d] %s\n', k_exp, numel(lista_E), lista_E(k_exp).descripcion);
    correr_modelo(lista_E(k_exp), dir_codigos, dir_resultados, mostrar_dynare);
end
fprintf('Experimentos terminados en %.0f segundos.\n', toc(t0));

% ------------------------- Multiplicadores ----------------------------
tabla_multiplicadores(dir_resultados);

% ----------------------------- Figuras --------------------------------
run(fullfile(raiz, 'exportar_figuras.m'));

fprintf('\nListo. Resultados en "%s" y figuras en "%s".\n', dir_resultados, dir_figuras);
