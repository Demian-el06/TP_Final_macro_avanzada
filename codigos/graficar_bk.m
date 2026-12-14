function graficar_bk(casos, gasto, H, archivo)
% Trayectorias de los experimentos de Baxter-King (t = 0 es antes del shock).
% casos: {S, etiqueta, color, estilo}. gasto: 'GB' o 'IG' (lo que sube).
% Y, C, I y el gasto en "unidades" (1 unidad = 1% del producto inicial);
% horas, salario y capital publico en %; tasa real y tau en pp.
    h = nueva_figura([100 100 1250 560]);
    t = 0:H;
    pan = {'G','Gasto que sube (unidades)'; 'Y','Producto (unidades)';
           'C','Consumo (unidades)'; 'I','Inversion privada (unidades)';
           'N','Horas (%)'; 'KG','Capital publico (%)';
           'r','Tasa real (pp)'; 'tau','Tasa impositiva (pp)'};
    if strcmp(gasto, 'GB'), pan(6,:) = {'w','Salario (%)'}; end
    for k = 1:8
        subplot(2,4,k); hold on;
        hs = zeros(numel(casos), 1);
        for c = 1:numel(casos)
            S = casos{c}{1}; d = S.dG;
            switch pan{k,1}
                case 'G',           y = (S.(gasto) - S.(gasto)(1))/d;
                case {'Y','C','I'}, y = (S.(pan{k,1}) - S.(pan{k,1})(1))/d;
                case {'N','KG','w'}, y = 100*(S.(pan{k,1})/S.(pan{k,1})(1) - 1);
                case 'r'
                    % tasa real entre t y t+1, menos la de estado estacionario
                    r = S.C(3:end)./(S.beta*S.C(2:end-1)) - 1;
                    y = [0; 100*(r - (1/S.beta - 1)); 0];
                case 'tau',         y = 100*(S.tau - S.tau(1));
            end
            hs(c) = trazar_serie(t, y(1:H+1), casos{c}{3}, 1.5, casos{c}{4});
        end
        plot(t, 0*t, 'k-', 'linewidth', 0.5);
        title(pan{k,2}); xlabel('Anios'); xlim([0 H]); grid on;
        if k == 1
            ylim([-0.1 1.4]);
            hl = legend(hs, cellfun(@(x) x{2}, casos, 'UniformOutput', false), 'location', 'east');
            set(hl, 'fontsize', 7);
        end
    end
    guardar_figura(h, archivo);
end
