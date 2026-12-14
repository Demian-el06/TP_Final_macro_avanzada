function S = correr_bk(caso, gam, gasto, dur)
% Corre rbc_gasto_inversion_bk.mod (prevision perfecta).
%   caso : 1 = regimen A (suma fija), 2 = regimen B (distorsivo)
%   gam  : productividad del capital publico
%   gasto: 1 = gasto basico, 2 = inversion publica
%   dur  : 0 = permanente, T = dura T anios
% S.(v) es la trayectoria de v para t = 0,1,...,301 (t = 0: antes del shock).
    limpiar_dynare('rbc_gasto_inversion_bk');
    clear -global M_ oo_ options_ oo_recursive_ estim_params_ bayestopt_ estimation_info dataset_ dataset_info
    global M_ oo_
    flags = sprintf('-DCASO=%d -DGAM=%g -DGASTO=%d -DDUR=%d', caso, gam, gasto, dur);
    salida = evalc(['dynare rbc_gasto_inversion_bk noclearall nolog ' flags]);
    if ~isfield(oo_, 'deterministic_simulation') || ~oo_.deterministic_simulation.status
        error('correr_bk: la simulacion no convergio (%s).\n%s', flags, salida(max(1,end-600):end));
    end
    nombres = cellstr(M_.endo_names);
    for i = 1:numel(nombres)
        S.(nombres{i}) = oo_.endo_simul(i, :)';
    end
    ex = cellstr(M_.exo_names);
    for i = 1:numel(ex)
        S.(ex{i}) = oo_.exo_simul(:, i);
    end
    p = @(n) M_.params(strcmp(n, cellstr(M_.param_names)));
    S.dG = p('dG'); S.Y0 = p('Y0'); S.beta = p('beta');
end
