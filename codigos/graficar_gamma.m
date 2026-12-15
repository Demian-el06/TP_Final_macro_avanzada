function graficar_gamma(D, archivo)
% Extension propia: producto ante un aumento permanente de la inversion
% publica para distintos valores de gamma, en los regimenes A y B.
% Producto en unidades (1 unidad = 1% del producto inicial).
    H = 40; t = 0:H;
    colores = [0.15 0.15 0.15; 0.00 0.38 0.95; 0.00 0.62 0.45; 1.00 0.55 0.00; 0.80 0.10 0.45];
    estilos = {':', '-', '--', '-.', '-'};
    grosor  = [1.5 1.5 1.5 1.5 2.2];
    titulos = {'Regimen A: suma fija', 'Regimen B: distorsivo'};
    h = nueva_figura([100 100 1000 420]);
    for caso = 1:2
        subplot(1, 2, caso); hold on;
        hs = zeros(numel(D.gammas_ext), 1);
        for k = 1:numel(D.gammas_ext)
            S = D.bkg{caso, k};
            y = (S.Y - S.Y(1))/S.dG;
            hs(k) = trazar_serie(t, y(1:H+1), colores(k, :), grosor(k), estilos{k});
        end
        plot(t, 0*t, 'k-', 'linewidth', 0.5);
        title(titulos{caso}); xlabel('Anios'); ylabel('Producto (unidades)');
        xlim([0 H]); grid on;
    end
    etiquetas = arrayfun(@(g) sprintf('gamma = %.2f', g), D.gammas_ext, 'UniformOutput', false);
    leyenda_abajo(h, hs, etiquetas);
    guardar_figura(h, archivo);
end
