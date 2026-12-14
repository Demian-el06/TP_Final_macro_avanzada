function guardar_figura(h, archivo)
% Guarda la figura h. La extension de archivo define el formato:
%   .png -> imagen (110 dpi)
%   .pdf -> PDF vectorial, con la pagina del tamanio de la figura
    [~, ~, ext] = fileparts(archivo);
    if strcmpi(ext, '.pdf')
        set(h, 'units', 'centimeters');
        pos = get(h, 'position');
        ancho = pos(3); alto = pos(4);
        set(h, 'paperunits', 'centimeters', 'papersize', [ancho alto], ...
               'paperpositionmode', 'manual', 'paperposition', [0 0 ancho alto]);
        if exist('OCTAVE_VERSION', 'builtin')
            print(h, archivo, '-dpdf');
        elseif exist('exportgraphics', 'file') == 2
            exportgraphics(h, archivo, 'ContentType', 'vector');
        else
            print(h, archivo, '-dpdf', '-painters');
        end
    else
        print(h, archivo, '-dpng', '-r110');
    end
    close(h);
end
