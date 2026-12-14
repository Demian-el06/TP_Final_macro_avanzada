function limpiar_dynare(modelo)
% Borra los archivos que genero la corrida anterior de un .mod. Como cada
% corrida reescribe los mismos archivos, MATLAB/Octave podrian usar la
% version guardada en memoria del modelo anterior (con otras opciones -D).
    if exist('OCTAVE_VERSION', 'builtin')
        confirm_recursive_rmdir(false);   % que Octave no pida confirmacion
    end
    for carpeta = {['+' modelo], modelo}
        if exist(carpeta{1}, 'dir') == 7
            rmdir(carpeta{1}, 's');
        end
    end
    clear functions %#ok<CLFUNC>
    rehash
end
