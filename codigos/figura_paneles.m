function fig = figura_paneles(paneles, series, H, archivo, visible)
% FIGURA_PANELES  Figura con varios paneles de respuestas y la guarda en PDF.
%
%   paneles : celda de filas {variable, unidad, título}
%   series  : celda de filas {res, shock, leyenda}
%   H       : horizonte en trimestres
%   archivo : ruta del PDF de salida
%   visible : 'on' u 'off'

colores = [0.00 0.27 0.53;     % azul
           0.80 0.33 0.10;     % naranja
           0.20 0.55 0.25;     % verde
           0.45 0.45 0.45];    % gris
estilos = {'-', '--', '-.', ':'};

etiquetas = struct('ug',  'Unidades del shock', ...
                   'pct', '% desvío del EE', ...
                   'pp',  'Puntos porcentuales', ...
                   'pb',  'Puntos básicos anuales', ...
                   'ppa', 'p.p. del PBI anual');

np = size(paneles, 1);
if np <= 4
    filas = 2; columnas = 2; alto = 15;
else
    filas = 3; columnas = 2; alto = 21;
end

fig = figure('Visible', visible, 'Color', 'w');
t   = 1:H;
for p = 1:np
    subplot(filas, columnas, p);
    hold on
    h = zeros(size(series, 1), 1);
    for s = 1:size(series, 1)
        x = trayectoria(series{s, 1}, paneles{p, 1}, paneles{p, 2}, series{s, 2}, H);
        h(s) = plot(t, x, estilos{s}, 'Color', colores(s, :), 'LineWidth', 1.6);
    end
    plot([1, H], [0, 0], 'k:', 'LineWidth', 0.5);
    hold off
    box on
    grid on
    xlim([1, H]);
    title(paneles{p, 3}, 'FontWeight', 'normal', 'FontSize', 11);
    ylabel(etiquetas.(paneles{p, 2}), 'FontSize', 9);
    if p > np - columnas
        xlabel('Trimestres', 'FontSize', 9);
    end
    set(gca, 'FontSize', 9);
end

% Deja lugar abajo para la leyenda común a todos los paneles
ejes = findobj(fig, 'Type', 'axes');
for k = 1:numel(ejes)
    pos = get(ejes(k), 'Position');
    set(ejes(k), 'Position', [pos(1), 0.07 + 0.92*pos(2), pos(3), 0.92*pos(4)]);
end
leg = legend(h, series(:, 3), 'Orientation', 'horizontal', 'FontSize', 9);
set(leg, 'Position', [0.1, 0.005, 0.8, 0.035]);
legend boxoff

guardar_pdf(fig, archivo, 18, alto);
end
