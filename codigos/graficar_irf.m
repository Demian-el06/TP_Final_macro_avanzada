function graficar_irf(casos, e, escala, archivo, panel5, kley, locley)
% IRFs de los shocks AR(1). casos: {R, etiqueta, color, grosor, estilo}.
% escala: un numero por caso que multiplica la IRF (para que el gasto suba
% 1% del producto). Desvios en % del estado estacionario; tau en pp.
    H = 40; t = 0:H-1;
    h = nueva_figura([100 100 1000 560]);
    p = {'Y','Producto (Y)'; 'C','Consumo (C)'; 'I','Inversion privada (I)';
         'N','Horas (N)'; panel5{:}; 'tau','Tasa impositiva (tau, pp)'};
    for k = 1:6
        subplot(2,3,k); hold on;
        hs = zeros(numel(casos), 1);
        for c = 1:numel(casos)
            R = casos{c}{1}; s = escala(c); v = p{k,1};
            if strcmp(v, 'tau')
                y = 100*s*R.(e).tau(1:H);
            else
                y = 100*s*R.(e).(v)(1:H)/R.ss.(v);
            end
            hs(c) = trazar_serie(t, y, casos{c}{3}, casos{c}{4}, casos{c}{5});
        end
        plot(t, 0*t, 'k-', 'linewidth', 0.5);
        title(p{k,2}); xlabel('Anios'); xlim([0 H-1]); grid on;
        if k == kley
            hl = legend(hs, cellfun(@(x) x{2}, casos, 'UniformOutput', false), 'location', locley);
            set(hl, 'fontsize', 8);
        end
    end
    guardar_figura(h, archivo);
end
