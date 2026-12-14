function [Y, N, K, C, tau, TR, B] = ee_fiscal(G, KG, alpha, beta, delta_K, gammaG, chi, theta, tau_bar, tr_bar, b_bar, psi_tau, rho_tau, psi_TR, reg)
% EE_FISCAL  Estado estacionario del bloque privado y fiscal.
%
% Dados los niveles de gasto público total G y de capital público KG,
% resuelve el estado estacionario de producto, horas, capital privado,
% consumo, tasa impositiva, transferencias y deuda. Lo llama el bloque
% steady_state_model de modelo_fiscal.mod.
%
% Con el gasto en los valores de calibración devuelve el EE de
% calibración (N = N_bar, tau = tau_bar). Si el gasto cambia en forma
% permanente, devuelve el nuevo EE: el instrumento fiscal que se ajusta
% depende del régimen (reg):
%   1 = suma fija: tau fijo, transferencias y deuda se ajustan
%   2 = distorsivo con deuda: tau y deuda se ajustan según la regla
%   3 = presupuesto equilibrado: B/Y = b_bar, tau se ajusta

r     = 1/beta - 1;
g0    = tau_bar - tr_bar - r*b_bar;   % gasto/producto de calibración
psiE  = psi_tau/(1 - rho_tau);        % respuesta de largo plazo de tau
opts  = optimset('TolX', 1e-14, 'Display', 'off');

if reg == 1
    tau = tau_bar;
else
    f = @(t) t - tau_implicito(t, G, KG, alpha, beta, delta_K, gammaG, chi, theta, ...
                                 tau_bar, tr_bar, b_bar, r, g0, psiE, psi_TR, reg);
    if abs(f(tau_bar)) < 1e-12
        tau = tau_bar;                    % EE de calibración
    else
        % Busca un intervalo [a, b] con cambio de signo alrededor de tau_bar
        paso = 0.005;
        a = tau_bar; b = tau_bar;
        fa = f(a);   fb = fa;
        while sign(fa) == sign(fb)
            a = max(a - paso, -0.9);
            b = min(b + paso, 0.95);
            fa = f(a); fb = f(b);
            if a <= -0.9 && b >= 0.95 && sign(fa) == sign(fb)
                error('ee_fiscal: no se encontró una tasa impositiva de estado estacionario.');
            end
        end
        tau = fzero(f, [a, b], opts);
    end
end

[Y, N, K, C] = bloque_privado(tau, G, KG, alpha, beta, delta_K, gammaG, chi, theta);

g = G/Y;
if reg == 3
    b  = b_bar;
    tr = tr_bar;
else
    db = (g - g0)/(psiE + psi_TR - r);
    b  = b_bar + db;
    tr = tr_bar - psi_TR*db;
end
B  = b*Y;
TR = tr*Y;
end

% ---------------------------------------------------------------------
function t_imp = tau_implicito(t, G, KG, alpha, beta, delta_K, gammaG, chi, theta, ...
                               tau_bar, tr_bar, b_bar, r, g0, psiE, psi_TR, reg)
% Tasa impositiva que cierra el presupuesto en EE, dado un tau de prueba.
Y = bloque_privado(t, G, KG, alpha, beta, delta_K, gammaG, chi, theta);
g = G/Y;
if reg == 3
    t_imp = g + tr_bar + r*b_bar;
else
    db    = (g - g0)/(psiE + psi_TR - r);
    t_imp = tau_bar + psiE*db;
end
end

% ---------------------------------------------------------------------
function [Y, N, K, C] = bloque_privado(t, G, KG, alpha, beta, delta_K, gammaG, chi, theta)
% EE privado dado tau: Euler del capital, demanda de capital, función de
% producción, recursos y oferta de trabajo.
rk  = (1/beta - 1 + delta_K)/(1 - t);
KY  = alpha/rk;                                         % K/Y
Bf  = KY^(alpha/(1 - alpha))*KG^(gammaG/(1 - alpha));   % Y = Bf*N
cy0 = 1 - delta_K*KY;                                   % (C + G)/Y
% Oferta de trabajo: theta*N^(1+chi)*C/Y = (1-t)*(1-alpha)
h    = @(n) theta*n.^(1 + chi)*cy0 - theta*n.^chi*G/Bf - (1 - t)*(1 - alpha);
nmin = G/(Bf*cy0);                % por debajo, el consumo sería negativo
lo   = nmin*(1 + 1e-10) + 1e-12;
hi   = max(1, 2*nmin);
while h(hi) <= 0
    hi = 2*hi;
end
N = fzero(h, [lo, hi], optimset('TolX', 1e-15, 'Display', 'off'));
Y = Bf*N;
K = KY*Y;
C = Y - delta_K*K - G;
end
