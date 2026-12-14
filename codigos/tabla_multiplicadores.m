function T = tabla_multiplicadores(dir_resultados)
% TABLA_MULTIPLICADORES  Multiplicadores del modelo y valores de los papers.
%
% Calcula:
%   - Para los experimentos de Baxter y King (previsión perfecta): el
%     multiplicador del primer año (promedio de los trimestres 1 a 4,
%     comparable con el "impacto" anual del paper) y el de largo plazo
%     (nuevo estado estacionario).
%   - Para los shocks a las autorizaciones (IRFs): el multiplicador en
%     valor presente de Leeper, Walker y Yang a 4, 12, 40 y 160 trimestres:
%       sum_j (1+r)^(-j) dY_j / sum_j (1+r)^(-j) dI^G_j
%
% Escribe resultados/multiplicadores.csv y devuelve la tabla como celda.

T = {};

% ------------------------ Baxter y King (1993) ------------------------
r = cargar(dir_resultados, 'bk_perm_sumafija');
T = fila(T, 'G^B permanente, suma fija', 'Y, primer año',  primer_anio(r, 'Y', 'GB'), 0.86);
T = fila(T, 'G^B permanente, suma fija', 'Y, largo plazo', largo_plazo(r, 'Y', 'GB'), 1.16);
T = fila(T, 'G^B permanente, suma fija', 'C, largo plazo', largo_plazo(r, 'C', 'GB'), -0.15);
T = fila(T, 'G^B permanente, suma fija', 'I, largo plazo', largo_plazo(r, 'I', 'GB'), 0.31);

r = cargar(dir_resultados, 'bk_perm_sinimpuesto');
T = fila(T, 'G^B permanente, sin impuesto distorsivo', 'Y, largo plazo', largo_plazo(r, 'Y', 'GB'), 1.20);

r = cargar(dir_resultados, 'bk_perm_presupuesto');
T = fila(T, 'G^B permanente, presupuesto equilibrado', 'Y, largo plazo', largo_plazo(r, 'Y', 'GB'), -1.10);

r = cargar(dir_resultados, 'bk_guerra_sumafija');
T = fila(T, 'Guerra de 4 años, suma fija', 'Y, primer año', primer_anio(r, 'Y', 'GB'), 0.56);

etiquetas = {'bk_invpub_g000', 'bk_invpub_g005', 'bk_invpub_g010'};
nombres   = {'gamma = 0', 'gamma = 0.05', 'gamma = 0.10'};
paper_Y   = [1.16, 2.64, 4.12];
paper_C   = [-0.15, 0.66, 1.48];
paper_I   = [0.31, 0.98, 1.65];
for k = 1:3
    r = cargar(dir_resultados, etiquetas{k});
    e = ['Inversión pública permanente, ', nombres{k}];
    T = fila(T, e, 'Y, largo plazo', largo_plazo(r, 'Y', 'IG'), paper_Y(k));
    T = fila(T, e, 'C, largo plazo', largo_plazo(r, 'C', 'IG'), paper_C(k));
    T = fila(T, e, 'I, largo plazo', largo_plazo(r, 'I', 'IG'), paper_I(k));
end

% ------------- Rezagos de implementación: valor presente ---------------
etiquetas = {'sf_N1', 'sf_N4', 'sf_N12', 'dist_N1', 'dist_N4', 'base', 'dist_N12_g000', 'dist_N12_g010'};
nombres   = {'Suma fija, N = 1', 'Suma fija, N = 4', 'Suma fija, N = 12', ...
             'Distorsivo, N = 1', 'Distorsivo, N = 4', 'Distorsivo, N = 12 (base)', ...
             'Distorsivo, N = 12, gamma = 0', 'Distorsivo, N = 12, gamma = 0.10'};
horizontes = [4, 12, 40, 160];
for k = 1:numel(etiquetas)
    r = cargar(dir_resultados, etiquetas{k});
    for h = horizontes
        T = fila(T, ['Shock a S: ', nombres{k}], sprintf('Y, valor presente a %d trimestres', h), ...
                 valor_presente(r, h), NaN);
    end
end

% ---------------------------- Guardar ---------------------------------
archivo = fullfile(dir_resultados, 'multiplicadores.csv');
fid = fopen(archivo, 'w');
fprintf(fid, 'experimento,medida,modelo,paper\n');
for k = 1:size(T, 1)
    if isnan(T{k, 4})
        paper = '';
    else
        paper = sprintf('%.2f', T{k, 4});
    end
    fprintf(fid, '"%s","%s",%.3f,%s\n', T{k, 1}, T{k, 2}, T{k, 3}, paper);
end
fclose(fid);

% ---------------------------- Consola ---------------------------------
fprintf('\n%-50s %-36s %8s %8s\n', 'Experimento', 'Medida', 'Modelo', 'Paper');
fprintf('%s\n', repmat('-', 1, 105));
for k = 1:size(T, 1)
    if isnan(T{k, 4})
        paper = '';
    else
        paper = sprintf('%8.2f', T{k, 4});
    end
    fprintf('%-50s %-36s %8.2f %8s\n', T{k, 1}, T{k, 2}, T{k, 3}, paper);
end
fprintf('\nTabla guardada en %s\n', archivo);
end

% ---------------------------------------------------------------------
function res = cargar(dir_resultados, etiqueta)
s   = load(fullfile(dir_resultados, [etiqueta, '.mat']));
res = s.res;
end

function T = fila(T, experimento, medida, modelo, paper)
T(end + 1, :) = {experimento, medida, modelo, paper};
end

function d = desvio_pf(res, var)
i = find(strcmp(res.endo_names, var), 1);
d = res.sim(i, :) - res.sim(i, 1);
end

function m = primer_anio(res, var, gasto)
cols = res.max_lag + (1:4);
dx = desvio_pf(res, var);
dg = desvio_pf(res, gasto);
m  = mean(dx(cols))/mean(dg(cols));
end

function m = largo_plazo(res, var, gasto)
dx = desvio_pf(res, var);
dg = desvio_pf(res, gasto);
m  = dx(end)/dg(end);
end

function m = valor_presente(res, h)
beta = res.params(strcmp(res.param_names, 'beta'));
desc = (1/beta).^(-(0:h - 1));          % (1+r)^(-j), con 1+r = 1/beta
dY = res.irfs.Y_eps_S(1:h);
dG = res.irfs.IG_eps_S(1:h);
m  = sum(desc(:).*dY(:))/sum(desc(:).*dG(:));
end
