function graficar_todo(D, carpeta, ext)
% Genera las figuras del trabajo (10 si estan las corridas de gamma) en la carpeta indicada.
%   D       : simulaciones guardadas por main.m
%   carpeta : carpeta de salida
%   ext     : '.png' o '.pdf'
    % Colores (mismos tonos de siempre, mas vivos) y estilos de linea para
    % que las series se distingan tambien en blanco y negro
    azul    = [0.00 0.38 0.95];   % regimen A, gamma = 0.05   -> linea lisa
    rojo    = [0.95 0.15 0.05];   % regimen B, gamma = 0.05   -> rayas
    celeste = [0.00 0.75 1.00];   % regimen A, gamma = 0      -> raya y punto
    naranja = [1.00 0.62 0.00];   % regimen B, gamma = 0      -> puntos
    gris    = [0.15 0.15 0.15];   % RBC canonico              -> puntos
    g = 1.5;                      % grosor de las lineas en las IRFs
    f = @(n) fullfile(carpeta, [n ext]);

    % ---------------- Parte 1: shocks AR(1) ------------------------------
    % Escala: la IRF de un shock de 1% al gasto (en logs) se reescala para
    % que el gasto suba 1% del producto de estado estacionario.
    eB = @(R) 0.01*R.ss.Y/R.eB.GB(1);
    eI = @(R) 0.01*R.ss.Y/R.eI.IG(1);

    graficar_irf({{D.RA, 'Regimen A: suma fija', azul, g, '-'}, ...
                  {D.RB, 'Regimen B: distorsivo', rojo, g, '--'}, ...
                  {D.RCan, 'RBC canonico (sin gobierno)', gris, g, ':'}}, ...
                 'eA', [1 1 1], f('fig1_productividad'), {'w', 'Salario (w)'});

    graficar_irf({{D.RA, 'Regimen A: suma fija', azul, g, '-'}, ...
                  {D.RB, 'Regimen B: distorsivo', rojo, g, '--'}}, ...
                 'eB', [eB(D.RA) eB(D.RB)], f('fig2_gasto_ar1'), {'w', 'Salario (w)'});

    graficar_irf({{D.RA0, 'A, gamma = 0', celeste, g, '-.'}, ...
                  {D.RB0, 'B, gamma = 0', naranja, g, ':'}, ...
                  {D.RA, 'A, gamma = 0.05', azul, g, '-'}, ...
                  {D.RB, 'B, gamma = 0.05', rojo, g, '--'}}, ...
                 'eI', [eI(D.RA0) eI(D.RB0) eI(D.RA) eI(D.RB)], f('fig3_inversion_ar1'), ...
                 {'KG', 'Capital publico (KG)'});

    % ---------------- Parte 2: Baxter y King -----------------------------
    d = @(dur) find(D.duraciones == dur);
    S = @(caso, g, gasto, dur) D.bk{caso, g, gasto, d(dur)};

    gasto_bk = {'fig4_gasto_permanente', 0, 40; 'fig5_gasto_4anios', 4, 20; 'fig8_gasto_1anio', 1, 20};
    for k = 1:size(gasto_bk, 1)
        dur = gasto_bk{k, 2};
        graficar_bk({{S(1, 1, 1, dur), 'Regimen A: suma fija', azul, '-'}, ...
                     {S(2, 1, 1, dur), 'Regimen B: distorsivo', rojo, '--'}}, ...
                    'GB', gasto_bk{k, 3}, f(gasto_bk{k, 1}));
    end

    inv_bk = {'fig6_inversion_permanente', 0, 40; 'fig7_inversion_4anios', 4, 20; 'fig9_inversion_1anio', 1, 20};
    for k = 1:size(inv_bk, 1)
        dur = inv_bk{k, 2};
        graficar_bk({{S(1, 2, 2, dur), 'A, gamma = 0', celeste, '-.'}, ...
                     {S(2, 2, 2, dur), 'B, gamma = 0', naranja, ':'}, ...
                     {S(1, 1, 2, dur), 'A, gamma = 0.05', azul, '-'}, ...
                     {S(2, 1, 2, dur), 'B, gamma = 0.05', rojo, '--'}}, ...
                    'IG', inv_bk{k, 3}, f(inv_bk{k, 1}));
    end

    % ---------------- Parte 3: extension propia, distintos gamma -----------
    if isfield(D, 'bkg')
        graficar_gamma(D, f('fig10_gamma'));
    end
end
