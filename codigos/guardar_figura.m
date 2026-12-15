function guardar_figura(h, archivo)
% Guarda la figura en PNG o PDF segun la extension. El PDF se guarda primero
% con un nombre temporal (Octave en Windows falla con rutas con tildes) y despues se copia.
    [~, ~, ext] = fileparts(archivo);
    if strcmpi(ext, '.pdf')
        set(h, 'units', 'centimeters');
        pos = get(h, 'position');
        ancho = pos(3); alto = pos(4);
        set(h, 'paperunits', 'centimeters', 'papersize', [ancho alto], ...
               'paperpositionmode', 'manual', 'paperposition', [0 0 ancho alto]);
        tmp = 'tmp_figura_exportada.pdf';
        if exist(tmp, 'file') == 2, delete(tmp); end
        if exist('OCTAVE_VERSION', 'builtin')
            print(h, tmp, '-dpdf');
        elseif exist('exportgraphics', 'file') == 2
            exportgraphics(h, tmp, 'ContentType', 'vector');
        else
            print(h, tmp, '-dpdf', '-painters');
        end
        close(h);
        if exist(tmp, 'file') ~= 2
            warning('No se pudo generar el PDF de %s.', archivo);
            return
        end
        [ok, msg] = copyfile(tmp, archivo, 'f');
        delete(tmp);
        if ~ok
            warning(['No se pudo escribir %s (%s). Si el PDF esta abierto en ', ...
                     'otro programa, cerralo y volve a correr.'], archivo, msg);
        end
    else
        print(h, archivo, '-dpng', '-r110');
        close(h);
    end
end
