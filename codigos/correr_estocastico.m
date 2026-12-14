function R = correr_estocastico(caso, gam, canon)
% Corre rbc_gasto_inversion.mod (shocks AR(1)) para el regimen A (1) o B (2)
% y una productividad del capital publico gam. Con canon = 1 corre el RBC
% canonico sin gobierno. Devuelve el estado estacionario (R.ss) y las IRFs
% en niveles a cada shock (R.eA, R.eB, R.eI).
    if nargin < 3, canon = 0; end
    limpiar_dynare('rbc_gasto_inversion');
    clear -global M_ oo_ options_ oo_recursive_ estim_params_ bayestopt_ estimation_info dataset_ dataset_info
    global M_ oo_
    salida = evalc(sprintf('dynare rbc_gasto_inversion noclearall nolog -DCASO=%d -DGAM=%g -DCANON=%d', ...
                           caso, gam, canon));
    if ~isfield(oo_, 'irfs')
        error('correr_estocastico: caso %d, gamma %g sin equilibrio unico.\n%s', caso, gam, ...
              salida(max(1, end-600):end));
    end
    vars   = {'Y','C','I','N','w','rK','K','KG','GB','IG','T','tau'};
    shocks = {'eA','eB','eI'};
    nombres = cellstr(M_.endo_names);
    for i = 1:numel(vars)
        v = vars{i};
        k = find(strcmp(v, nombres));
        if isempty(k), R.ss.(v) = 0; else, R.ss.(v) = oo_.steady_state(k); end
        for j = 1:numel(shocks)
            campo = [v '_' shocks{j}];
            if isfield(oo_.irfs, campo)
                R.(shocks{j}).(v) = oo_.irfs.(campo)(:);
            else
                R.(shocks{j}).(v) = zeros(100, 1);   % variable que no se mueve
            end
        end
    end
    R.beta = M_.params(strcmp('beta', cellstr(M_.param_names)));
end
