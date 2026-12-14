%% =====================================================================
%  exportar_figuras.m
%  Genera todas las figuras del trabajo y las guarda como PDF vectorial
%  en la carpeta figuras/.
%
%  Usa los resultados guardados por main.m en resultados/*.mat, así que
%  puede correrse solo (sin volver a correr Dynare) una vez que main.m
%  terminó al menos una vez.
%  =====================================================================

raiz_fig = fileparts(mfilename('fullpath'));
addpath(fullfile(raiz_fig, 'codigos'));
dir_res  = fullfile(raiz_fig, 'resultados');
dir_fig  = fullfile(raiz_fig, 'figuras');
if exist(dir_fig, 'dir') ~= 7, mkdir(dir_fig); end

ver_figuras = 'off';      % 'on' para que además se abran en pantalla

cargar = @(etq) getfield(load(fullfile(dir_res, [etq, '.mat'])), 'res');

fprintf('\nGenerando figuras en PDF...\n');

% ---------------------------------------------------------------------
% Figura 1. Réplica B&K: aumento permanente de G^B, suma fija vs.
% impuestos distorsivos con presupuesto equilibrado (B&K, Figs. 2 y 4).
% ---------------------------------------------------------------------
paneles = {'Y',   'ug',  'Producto';
           'C',   'ug',  'Consumo';
           'I',   'ug',  'Inversión privada';
           'N',   'pct', 'Horas';
           'tau', 'pp',  'Tasa impositiva';
           'r',   'pb',  'Tasa de interés real'};
series  = {cargar('bk_perm_sumafija'),    '', 'Suma fija';
           cargar('bk_perm_presupuesto'), '', 'Distorsivo (presupuesto equilibrado)'};
figura_paneles(paneles, series, 80, fullfile(dir_fig, 'fig1_bk_gasto_permanente.pdf'), ver_figuras);

% ---------------------------------------------------------------------
% Figura 2. Réplica B&K: guerra de 4 años (16 trimestres) (B&K, Fig. 4).
% ---------------------------------------------------------------------
paneles = {'GB',  'ug',  'Gasto público básico';
           'tau', 'pp',  'Tasa impositiva';
           'Y',   'ug',  'Producto';
           'C',   'ug',  'Consumo';
           'I',   'ug',  'Inversión privada';
           'N',   'pct', 'Horas'};
series  = {cargar('bk_guerra_sumafija'),    '', 'Suma fija';
           cargar('bk_guerra_presupuesto'), '', 'Distorsivo (presupuesto equilibrado)'};
figura_paneles(paneles, series, 80, fullfile(dir_fig, 'fig2_bk_guerra.pdf'), ver_figuras);

% ---------------------------------------------------------------------
% Figura 3. Réplica B&K: aumento permanente de la inversión pública,
% capital público productivo vs. improductivo (B&K, Fig. 5).
% ---------------------------------------------------------------------
paneles = {'Y',  'ug',  'Producto';
           'C',  'ug',  'Consumo';
           'I',  'ug',  'Inversión privada';
           'N',  'pct', 'Horas';
           'KG', 'pct', 'Capital público';
           'w',  'pct', 'Salario'};
series  = {cargar('bk_invpub_g005'), '', 'Productivo (\gamma = 0.05)';
           cargar('bk_invpub_g000'), '', 'Improductivo (\gamma = 0)'};
figura_paneles(paneles, series, 120, fullfile(dir_fig, 'fig3_bk_inversion_publica.pdf'), ver_figuras);

% ---------------------------------------------------------------------
% Figura 4. Mismo shock (TFP +1%) en el RBC canónico y en el modelo.
% ---------------------------------------------------------------------
paneles = {'Y',   'pct', 'Producto';
           'C',   'pct', 'Consumo';
           'I',   'pct', 'Inversión privada';
           'N',   'pct', 'Horas';
           'tau', 'pp',  'Tasa impositiva';
           'BY',  'ppa', 'Deuda / PBI anual'};
series  = {cargar('canonico'), 'eps_A', 'RBC canónico';
           cargar('base'),     'eps_A', 'Modelo base (deuda, N = 12)'};
figura_paneles(paneles, series, 40, fullfile(dir_fig, 'fig4_tfp_canonico_vs_modelo.pdf'), ver_figuras);

% ---------------------------------------------------------------------
% Figura 5. Rezagos de implementación con suma fija: shock a las
% autorizaciones con N = 1, 4 y 12 trimestres.
% ---------------------------------------------------------------------
paneles = {'IG', 'ug',  'Inversión pública (gasto efectivo)';
           'KG', 'pct', 'Capital público';
           'Y',  'ug',  'Producto';
           'C',  'ug',  'Consumo';
           'I',  'ug',  'Inversión privada';
           'N',  'pct', 'Horas'};
series  = {cargar('sf_N1'),  'eps_S', 'Sin rezago (N = 1)';
           cargar('sf_N4'),  'eps_S', 'N = 4';
           cargar('sf_N12'), 'eps_S', 'N = 12'};
figura_paneles(paneles, series, 80, fullfile(dir_fig, 'fig5_rezagos_suma_fija.pdf'), ver_figuras);

% ---------------------------------------------------------------------
% Figura 6. Rezagos y financiamiento: N = 12 con suma fija vs.
% impuestos distorsivos con deuda, y distorsivo sin rezago.
% ---------------------------------------------------------------------
paneles = {'Y',   'ug',  'Producto';
           'C',   'ug',  'Consumo';
           'I',   'ug',  'Inversión privada';
           'N',   'pct', 'Horas';
           'tau', 'pp',  'Tasa impositiva';
           'BY',  'ppa', 'Deuda / PBI anual'};
series  = {cargar('sf_N12'),  'eps_S', 'Suma fija, N = 12';
           cargar('base'),    'eps_S', 'Distorsivo con deuda, N = 12';
           cargar('dist_N1'), 'eps_S', 'Distorsivo con deuda, N = 1'};
figura_paneles(paneles, series, 120, fullfile(dir_fig, 'fig6_rezagos_financiamiento.pdf'), ver_figuras);

% ---------------------------------------------------------------------
% Figura 7. Productividad del capital público con rezagos y deuda.
% ---------------------------------------------------------------------
paneles = {'Y', 'ug',  'Producto';
           'C', 'ug',  'Consumo';
           'I', 'ug',  'Inversión privada';
           'N', 'pct', 'Horas'};
series  = {cargar('dist_N12_g000'), 'eps_S', '\gamma = 0';
           cargar('base'),          'eps_S', '\gamma = 0.05 (base)';
           cargar('dist_N12_g010'), 'eps_S', '\gamma = 0.10'};
figura_paneles(paneles, series, 120, fullfile(dir_fig, 'fig7_rezagos_productividad.pdf'), ver_figuras);

% ---------------------------------------------------------------------
% Figura 8. Shock al gasto básico en el modelo base: suma fija vs.
% distorsivo con deuda (los rezagos no afectan al gasto básico).
% ---------------------------------------------------------------------
paneles = {'Y',   'ug',  'Producto';
           'C',   'ug',  'Consumo';
           'I',   'ug',  'Inversión privada';
           'N',   'pct', 'Horas';
           'tau', 'pp',  'Tasa impositiva';
           'BY',  'ppa', 'Deuda / PBI anual'};
series  = {cargar('sf_N12'), 'eps_B', 'Suma fija';
           cargar('base'),   'eps_B', 'Distorsivo con deuda'};
figura_paneles(paneles, series, 80, fullfile(dir_fig, 'fig8_gasto_basico.pdf'), ver_figuras);

close all
fprintf('Figuras guardadas en %s\n', dir_fig);
