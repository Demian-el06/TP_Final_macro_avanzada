function h = nueva_figura(pos)
% Crea una figura invisible para guardar en PNG o PDF. En Octave sin interfaz
% grafica (octave-cli) los toolkits OpenGL no pueden imprimir: se cambia a
% gnuplot (el cambio solo tiene efecto despues de inicializar el sistema
% grafico, por eso se crea y cierra una figura auxiliar).
    if exist('OCTAVE_VERSION', 'builtin') && ~isguirunning() ...
            && ~strcmp(graphics_toolkit(), 'gnuplot')
        hx = figure('visible', 'off'); close(hx);
        graphics_toolkit('gnuplot');
    end
    h = figure('visible', 'off', 'position', pos);
end
