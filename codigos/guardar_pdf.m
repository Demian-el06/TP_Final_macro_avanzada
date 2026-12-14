function guardar_pdf(fig, archivo, ancho, alto)
% GUARDAR_PDF  Guarda una figura como PDF vectorial (MATLAB u Octave).
%
%   ancho, alto : tamaño de la página en centímetros

set(fig, 'Units', 'centimeters');
set(fig, 'Position', [2, 2, ancho, alto]);
set(fig, 'PaperUnits', 'centimeters');
set(fig, 'PaperSize', [ancho, alto]);
set(fig, 'PaperPositionMode', 'manual');
set(fig, 'PaperPosition', [0, 0, ancho, alto]);

if exist('OCTAVE_VERSION', 'builtin') ~= 0
    print(fig, archivo, '-dpdf');
elseif exist('exportgraphics', 'file') == 2
    exportgraphics(fig, archivo, 'ContentType', 'vector');   % MATLAB R2020a o posterior
else
    print(fig, archivo, '-dpdf', '-painters');
end
end
