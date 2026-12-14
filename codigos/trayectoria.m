function x = trayectoria(res, var, unidad, shock, H)
% TRAYECTORIA  Respuesta de una variable a un shock, en las unidades pedidas.
%
%   res    : resultados guardados por correr_modelo
%   var    : nombre de la variable ('Y', 'C', ...) o 'BY' (deuda/producto)
%   unidad : 'ug'  -> unidades del shock: desvío en niveles / (1% de Y de EE)
%                     (las "commodity units" de Baxter y King)
%            'pct' -> desvío porcentual respecto del EE inicial
%            'pp'  -> desvío en puntos porcentuales (para tasas como tau)
%            'pb'  -> desvío en puntos básicos anualizados (para r)
%            'ppa' -> solo para 'BY': puntos porcentuales del PBI anual
%   shock  : nombre del shock (solo para IRFs): 'eps_A', 'eps_B', 'eps_S'
%   H      : horizonte en trimestres
%
% Para IRFs (stoch_simul) el desvío es respecto del EE. Para previsión
% perfecta es respecto del EE inicial (período 0).

if strcmp(var, 'BY')
    dB = desvio(res, 'B', shock, H);
    dY = desvio(res, 'Y', shock, H);
    B0 = valor_ee(res, 'B');
    Y0 = valor_ee(res, 'Y');
    if strcmp(res.tipo, 'pf')
        x = 100*((B0 + dB)./(4*(Y0 + dY)) - B0/(4*Y0));
    else
        x = 100*(dB/Y0 - B0*dY/Y0^2)/4;     % aproximación lineal
    end
    return
end

d   = desvio(res, var, shock, H);
ee  = valor_ee(res, var);
Y0  = valor_ee(res, 'Y');

switch unidad
    case 'ug'
        x = d/(0.01*Y0);
    case 'pct'
        x = 100*d/ee;
    case 'pp'
        x = 100*d;
    case 'pb'
        x = 4*1e4*d;
    otherwise
        error('Unidad desconocida: %s', unidad);
end
end

% ---------------------------------------------------------------------
function d = desvio(res, var, shock, H)
if strcmp(res.tipo, 'irf')
    campo = [var, '_', shock];
    d = zeros(1, H);
    if isfield(res.irfs, campo)          % Dynare omite las IRFs nulas
        v = res.irfs.(campo)(:)';
        n = min(H, numel(v));
        d(1:n) = v(1:n);
    end
else
    i    = indice(res, var);
    cols = res.max_lag + (1:H);
    d    = res.sim(i, cols) - res.sim(i, 1);
end
end

% ---------------------------------------------------------------------
function v = valor_ee(res, var)
i = indice(res, var);
if strcmp(res.tipo, 'irf')
    v = res.ss(i);
else
    v = res.sim(i, 1);                   % EE inicial
end
end

% ---------------------------------------------------------------------
function i = indice(res, var)
i = find(strcmp(res.endo_names, var), 1);
if isempty(i)
    error('La variable %s no está en el modelo.', var);
end
end
