function escribir_resultados(D, archivo)
% Escribe el resumen numerico de todas las simulaciones en un .txt.
    fid = fopen(archivo, 'w');
    p = @(varargin) fprintf(fid, varargin{:});

    p('RESULTADOS - RBC con gasto e inversion publica (gamma = 0.05 salvo aclaracion)\n');
    p('Regimen A: tau fijo en 0.2 y el impuesto de suma fija T se ajusta.\n');
    p('Regimen B: T fijo y tau se ajusta. Ambos parten del mismo estado estacionario.\n\n');

    % ----------------------- Estado estacionario --------------------------
    s = D.RA.ss; c = D.RCan.ss;
    p('ESTADO ESTACIONARIO (igual en A y B)    Modelo   RBC canonico\n');
    nombres = {'Y','C','I','K','N','KG','tau','T'};
    for k = 1:numel(nombres)
        p('  %-6s %31.4f %13.4f\n', nombres{k}, s.(nombres{k}), c.(nombres{k}));
    end
    p('  %-6s %31.4f %13.4f\n', 'K/Y',  s.K/s.Y,  c.K/c.Y);
    p('  %-6s %31.4f %13.4f\n', 'IG/Y', s.IG/s.Y, c.IG/c.Y);
    p('  %-6s %31.4f %13.4f\n\n', 'G/Y', (s.GB + s.IG)/s.Y, (c.GB + c.IG)/c.Y);

    % ----------------------- Parte 1: AR(1) -------------------------------
    p('PARTE 1 - SHOCKS AR(1) (rho = 0.9): multiplicador del producto dY/dG\n');
    p('  Impacto = dY/dG en t = 1. Acumulado = suma descontada (beta^t) de dY / suma descontada de dG.\n');
    p('  %-40s | %8s | %8s\n', 'Shock y regimen', 'Impacto', 'Acumul.');
    filas = {D.RA,  'eB', 'GB', 'Gasto basico, A, gamma=0.05';
             D.RB,  'eB', 'GB', 'Gasto basico, B, gamma=0.05';
             D.RA,  'eI', 'IG', 'Inversion publica, A, gamma=0.05';
             D.RB,  'eI', 'IG', 'Inversion publica, B, gamma=0.05';
             D.RA0, 'eI', 'IG', 'Inversion publica, A, gamma=0';
             D.RB0, 'eI', 'IG', 'Inversion publica, B, gamma=0'};
    for k = 1:size(filas, 1)
        R = filas{k, 1}; e = filas{k, 2}; g = filas{k, 3};
        dY = R.(e).Y; dG = R.(e).(g);
        desc = R.beta.^(0:numel(dY) - 1)';
        p('  %-40s | %8.2f | %8.2f\n', filas{k, 4}, dY(1)/dG(1), sum(desc.*dY)/sum(desc.*dG));
    end
    p('  Shock de productividad 1%%: Y sube %.2f%% (A), %.2f%% (B) y %.2f%% (RBC canonico) en t = 1\n\n', ...
      100*D.RA.eA.Y(1)/D.RA.ss.Y, 100*D.RB.eA.Y(1)/D.RB.ss.Y, 100*D.RCan.eA.Y(1)/D.RCan.ss.Y);

    % ----------------------- Parte 2: Baxter y King -----------------------
    d = @(dur) find(D.duraciones == dur);
    S = @(caso, g, gasto, dur) D.bk{caso, g, gasto, d(dur)};
    u = @(S, v, t) (S.(v)(t + 1) - S.(v)(1))/S.dG;        % unidades de gasto
    lp = @(S, v) (S.(v)(end) - S.(v)(1))/S.dG;            % largo plazo

    exper = {1, 1, 1, 'Gasto basico, A',          '1.16';
             2, 1, 1, 'Gasto basico, B',          '-1.10';
             1, 1, 2, 'Inversion, A, gamma=0.05', '2.64';
             2, 1, 2, 'Inversion, B, gamma=0.05', '-';
             1, 2, 2, 'Inversion, A, gamma=0',    '1.16';
             2, 2, 2, 'Inversion, B, gamma=0',    '-1.10'};

    p('PARTE 2 - BAXTER Y KING: aumentos PERMANENTES (unidades de gasto; N en %%; tau en pp)\n');
    p('  %-26s | %6s %6s %6s | %6s %6s %6s | %6s %6s | %8s\n', 'Experimento', ...
      'Y t=1', 'C t=1', 'I t=1', 'Y LP', 'C LP', 'I LP', 'N% LP', 'tau LP', 'BK Y LP');
    for k = 1:size(exper, 1)
        X = S(exper{k, 1}, exper{k, 2}, exper{k, 3}, 0);
        p('  %-26s | %6.2f %6.2f %6.2f | %6.2f %6.2f %6.2f | %6.2f %6.2f | %8s\n', exper{k, 4}, ...
          u(X, 'Y', 1), u(X, 'C', 1), u(X, 'I', 1), lp(X, 'Y'), lp(X, 'C'), lp(X, 'I'), ...
          100*(X.N(end)/X.N(1) - 1), 100*(X.tau(end) - X.tau(1)), exper{k, 5});
    end
    p('  Tasa real al impacto (gasto basico, A): %+.2f pp\n\n', ...
      tasa_real(S(1, 1, 1, 0)));

    p('PARTE 2 - BAXTER Y KING: aumentos por 4 ANIOS\n');
    p('  %-26s | %6s %6s %6s | %8s | %8s\n', 'Experimento', 'Y t=1', 'C t=1', 'I t=1', 'Y medio', 'Y t=5');
    for k = 1:size(exper, 1)
        X = S(exper{k, 1}, exper{k, 2}, exper{k, 3}, 4);
        ym = mean(arrayfun(@(t) u(X, 'Y', t), 1:4));
        p('  %-26s | %6.2f %6.2f %6.2f | %8.2f | %8.2f\n', exper{k, 4}, ...
          u(X, 'Y', 1), u(X, 'C', 1), u(X, 'I', 1), ym, u(X, 'Y', 5));
    end
    p('\n');

    p('PARTE 2 - BAXTER Y KING: aumentos por 1 ANIO\n');
    p('  %-26s | %6s %6s %6s | %6s %6s | %8s\n', 'Experimento', 'Y t=1', 'C t=1', 'I t=1', 'N% t=1', 'Y t=5', 'Y suma60');
    for k = 1:size(exper, 1)
        X = S(exper{k, 1}, exper{k, 2}, exper{k, 3}, 1);
        p('  %-26s | %6.2f %6.2f %6.2f | %6.2f %6.2f | %8.2f\n', exper{k, 4}, ...
          u(X, 'Y', 1), u(X, 'C', 1), u(X, 'I', 1), 100*(X.N(2)/X.N(1) - 1), u(X, 'Y', 5), ...
          sum(arrayfun(@(t) u(X, 'Y', t), 1:60)));
    end
    p('\n');

    p('PARTE 2 - DURACION DEL AUMENTO DEL GASTO BASICO Y MULTIPLICADOR DE IMPACTO\n');
    p('  %-10s | %8s | %8s | %8s\n', 'Duracion', 'Reg. A', 'Reg. B', 'BK');
    bk = [0.20 0.36 0.56 0.69 0.80 0.86 0.86];
    durs = [1 2 4 6 10 20 0];
    for k = 1:numel(durs)
        if durs(k) == 0, nom = 'permanente'; else, nom = sprintf('%d anios', durs(k)); end
        p('  %-10s | %8.2f | %8.2f | %8.2f\n', nom, u(S(1, 1, 1, durs(k)), 'Y', 1), ...
          u(S(2, 1, 1, durs(k)), 'Y', 1), bk(k));
    end
    % ----------------------- Parte 3: distintos gamma ---------------------
    if isfield(D, 'bkg')
        p('\nPARTE 3 - EXTENSION PROPIA: inversion publica PERMANENTE con distintos gamma\n');
        p('  %-34s', 'gamma');
        p(' %7.2f', D.gammas_ext); p('\n');
        bkt = [1.16 2.64 4.12 7.09 13.02];   % Baxter y King, Tabla 4 (13.02 es gamma = 0.40)
        filas_g = {1, 'Y', 1, 'Regimen A: Y al impacto';
                   1, 'Y', 0, 'Regimen A: Y largo plazo';
                   2, 'Y', 1, 'Regimen B: Y al impacto';
                   2, 'Y', 0, 'Regimen B: Y largo plazo';
                   2, 'tau', 0, 'Regimen B: tau largo plazo (pp)'};
        for r = 1:size(filas_g, 1)
            p('  %-34s', filas_g{r, 4});
            for k = 1:numel(D.gammas_ext)
                X = D.bkg{filas_g{r, 1}, k};
                if strcmp(filas_g{r, 2}, 'tau')
                    v = 100*(X.tau(end) - X.tau(1));
                elseif filas_g{r, 3} == 1
                    v = u(X, 'Y', 1);
                else
                    v = lp(X, 'Y');
                end
                p(' %7.2f', v);
            end
            p('\n');
        end
        p('  %-34s', 'Baxter y King, Tabla 4 (A, Y LP)'); p(' %7.2f', bkt); p('\n');
    end

    fclose(fid);
    fprintf('Resumen numerico guardado en %s\n', archivo);
end

function dr = tasa_real(S)
% Cambio de la tasa real entre t = 1 y t = 2 respecto del estado estacionario, en pp.
    r  = S.C(3)/(S.beta*S.C(2)) - 1;
    dr = 100*(r - (1/S.beta - 1));
end
