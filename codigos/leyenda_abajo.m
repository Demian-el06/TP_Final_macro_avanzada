function leyenda_abajo(h, hs, etiquetas)
% Leyenda horizontal abajo de todos los paneles, para que no tape las lineas.
% Se dibuja en unos ejes invisibles al pie de la figura.
    margen = 0.10;

    % achicar los paneles para dejar lugar abajo
    ejes = findobj(h, 'type', 'axes');
    for k = 1:numel(ejes)
        p = get(ejes(k), 'position');
        set(ejes(k), 'position', [p(1), margen + p(2)*(1 - margen), p(3), p(4)*(1 - margen)]);
    end

    % ejes vacios con copias de las lineas
    ax = axes('parent', h, 'position', [0 0 1 margen]);
    hold(ax, 'on');
    copias = zeros(numel(hs), 1);
    for k = 1:numel(hs)
        copias(k) = plot(ax, NaN, NaN, get(hs(k), 'linestyle'), ...
                         'color', get(hs(k), 'color'), 'linewidth', get(hs(k), 'linewidth'));
    end
    set(ax, 'visible', 'off', 'xlim', [0 1], 'ylim', [0 1]);

    hl = legend(ax, copias, etiquetas, 'orientation', 'horizontal', 'location', 'north');
    set(hl, 'fontsize', 10, 'box', 'off');
end
