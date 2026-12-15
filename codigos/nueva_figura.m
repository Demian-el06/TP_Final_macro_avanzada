function h = nueva_figura(pos)
% Figura invisible para guardar. En Octave sin interfaz grafica hay que usar gnuplot.
    if exist('OCTAVE_VERSION', 'builtin') && ~isguirunning() ...
            && ~strcmp(graphics_toolkit(), 'gnuplot')
        hx = figure('visible', 'off'); close(hx);
        graphics_toolkit('gnuplot');
    end
    h = figure('visible', 'off', 'position', pos);
end
