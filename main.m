%% =====================================================================
%  RBC CON GASTO E INVERSION PUBLICA - corre todo el trabajo
%
%  1. Agrega Dynare al path (si no esta).
%  2. Corre el modelo con shocks AR(1) (rbc_gasto_inversion.mod), los
%     experimentos de Baxter y King (rbc_gasto_inversion_bk.mod), en los
%     regimenes A (suma fija) y B (distorsivo), el RBC canonico y la
%     extension propia (inversion publica con distintos valores de gamma).
%  3. Guarda las simulaciones en resultados/simulaciones.mat.
%  4. Escribe figuras/resultados.txt y las figuras en PNG (figuras/).
%  5. Exporta las mismas figuras en PDF (figuras/pdf/).
%
%  Uso: abrir MATLAB u Octave y correr este archivo (boton Run).
%  No hace falta cambiar ninguna ruta.
%  =====================================================================

clear; close all; clc;

raiz      = fileparts(mfilename('fullpath'));
dir_cod   = fullfile(raiz, 'codigos');
dir_res   = fullfile(raiz, 'resultados');
dir_fig   = fullfile(raiz, 'figuras');
if exist(dir_res, 'dir') ~= 7, mkdir(dir_res); end
if exist(dir_fig, 'dir') ~= 7, mkdir(dir_fig); end
addpath(dir_cod);
agregar_dynare();

dir_inicial = pwd;
cd(dir_cod);
try
    % ----------------- Parte 1: shocks AR(1) ------------------------------
    fprintf('Parte 1: shocks AR(1)...\n');
    D.RA   = correr_estocastico(1, 0.05);      % regimen A, gamma = 0.05
    D.RB   = correr_estocastico(2, 0.05);      % regimen B, gamma = 0.05
    D.RA0  = correr_estocastico(1, 0);         % regimen A, gamma = 0
    D.RB0  = correr_estocastico(2, 0);         % regimen B, gamma = 0
    D.RCan = correr_estocastico(1, 0, 1);      % RBC canonico (sin gobierno)

    % ----------------- Parte 2: experimentos de Baxter y King -------------
    % D.bk{caso, g, gasto, d}: caso 1-2, g (1: gamma 0.05, 2: gamma 0),
    % gasto 1-2 (basico, inversion), d indice en D.duraciones.
    fprintf('Parte 2: experimentos de Baxter y King...\n');
    D.duraciones = [0 1 2 4 6 10 20];          % 0 = permanente
    D.gammas     = [0.05 0];
    for caso = 1:2
        for gasto = 1:2
            for g = 1:2
                if gasto == 1 && g == 2, continue; end   % el gasto basico no depende de gamma
                for d = 1:numel(D.duraciones)
                    dur = D.duraciones(d);
                    if gasto == 2 && ~ismember(dur, [0 1 4]), continue; end
                    D.bk{caso, g, gasto, d} = correr_bk(caso, D.gammas(g), gasto, dur);
                end
            end
        end
    end
    % ----------------- Parte 3: extension propia, distintos gamma ---------
    % Aumento permanente de la inversion publica para varios valores de la
    % productividad del capital publico, en los dos regimenes.
    % D.bkg{caso, k}: caso 1-2, k indice en D.gammas_ext.
    fprintf('Parte 3: inversion publica permanente con distintos gamma...\n');
    D.gammas_ext = [0 0.05 0.10 0.20 0.39];
    for caso = 1:2
        for k = 1:numel(D.gammas_ext)
            D.bkg{caso, k} = correr_bk(caso, D.gammas_ext(k), 2, 0);
        end
    end
catch err
    cd(dir_inicial);
    rethrow(err);
end
cd(dir_inicial);

save(fullfile(dir_res, 'simulaciones.mat'), 'D', '-v7');

% ----------------- Resultados y figuras ---------------------------------
escribir_resultados(D, fullfile(dir_fig, 'resultados.txt'));
fprintf('Figuras en PNG...\n');
graficar_todo(D, dir_fig, '.png');
run(fullfile(raiz, 'exportar_figuras_pdf.m'));

fprintf('\nListo. Resultados en %s\n', dir_fig);
