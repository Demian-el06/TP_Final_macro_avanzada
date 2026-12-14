function hl = trazar_serie(t, y, color, grosor, estilo)
% Dibuja una serie con su color y estilo de linea ('-' lisa, '--' rayas,
% '-.' raya y punto, ':' puntos), para que las curvas se distingan tambien
% en blanco y negro. Devuelve el objeto de la linea para la leyenda.
    hl = plot(t(:), y(:), estilo, 'color', color, 'linewidth', grosor);
end
