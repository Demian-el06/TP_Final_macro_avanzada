function hl = trazar_serie(t, y, color, grosor, estilo)
% Grafica una serie con su color y tipo de linea.
    hl = plot(t(:), y(:), estilo, 'color', color, 'linewidth', grosor);
end
