function limpiar_dynare(modelo)
% Borra los archivos generados por la corrida anterior del .mod, para que
% MATLAB/Octave no usen la version vieja que quedo en memoria.
    if exist('OCTAVE_VERSION', 'builtin')
        confirm_recursive_rmdir(false);
    end
    for carpeta = {['+' modelo], modelo}
        if exist(carpeta{1}, 'dir') == 7
            rmdir(carpeta{1}, 's');
        end
    end
    clear functions %#ok<CLFUNC>
    rehash
end
