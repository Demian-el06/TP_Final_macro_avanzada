function leyenda_abajo(h, hs, etiquetas)
% Pone una sola leyenda horizontal debajo de todos los paneles de la figura h,
% fuera de los ejes, para que no tape ninguna linea.
%   hs        : lineas de un panel (una por serie)
%   etiquetas : nombres de las series, en el mismo orden
% La leyenda se dibuja en unos ejes vacios e invisibles que ocupan una franja
% al pie de la figura (funciona igual en MATLAB y en Octave).
    margen = 0.10;   % alto de la franja inferior (fraccion de la figura)

    % 1) Achicar verticalmente los paneles para liberar la franja de abajo
    ejes = findobj(h, 'type', 'axes');
    for k = 1:numel(ejes)
        p = get(ejes(k), 'position');
        set(ejes(k), 'position', [p(1), margen + p(2)*(1 - margen), p(3), p(4)*(1 - margen)]);
    end

    % 2) Ejes vacios en la franja, con copias invisibles de las lineas
    ax = axes('parent', h, 'position', [0 0 1 margen]);
    hold(ax, 'on');
    copias = zeros(numel(hs), 1);
    for k = 1:numel(hs)
        copias(k) = plot(ax, NaN, NaN, get(hs(k), 'linestyle'), ...
                         'color', get(hs(k), 'color'), 'linewidth', get(hs(k), 'linewidth'));
    end
    set(ax, 'visible', 'off', 'xlim', [0 1], 'ylim', [0 1]);

    % 3) Leyenda centrada en esa franja
    hl = legend(ax, copias, etiquetas, 'orientation', 'horizontal', 'location', 'north');
    set(hl, 'fontsize', 10, 'box', 'off');
end
