// =====================================================================
// RBC con gasto público, inversión pública productiva, deuda y
// rezagos de implementación.
//   Hogares: Sims (2024). Impuestos: Baxter y King (1993).
//   Rezagos de implementación: Leeper, Walker y Yang (2010).
// Frecuencia trimestral. Ver anexo_modelo.tex para la derivación.
//
// Este archivo NO se corre directamente: lo llama main.m con
// distintas opciones del macroprocesador (-D...). Si se corre solo,
// usa los valores por defecto (modelo base, IRFs estocásticas).
// =====================================================================

// --------------------------- Opciones --------------------------------
// NLAG    : trimestres que tarda un proyecto en volverse productivo (N)
// REGIMEN : 1 = suma fija (tau fijo, transferencias ajustan)
//           2 = distorsivo con deuda (tau responde a la deuda, Sims)
//           3 = presupuesto equilibrado (Baxter y King: B/Y constante)
// SIM     : 1 = IRFs estocásticas (stoch_simul)
//           2 = aumento permanente de G^B (previsión perfecta)
//           3 = "guerra": G^B sube 16 trimestres (previsión perfecta)
//           4 = aumento permanente de las autorizaciones S (prev. perfecta)
// GAMMAG   : productividad del capital público
// BBAR    : deuda / producto trimestral en el estado estacionario
// TRBAR   : transferencias / producto en el estado estacionario
// CANON   : 1 = RBC canónico (sin gobierno)
@#ifndef NLAG
  @#define NLAG = 12
@#endif
@#ifndef REGIMEN
  @#define REGIMEN = 2
@#endif
@#ifndef SIM
  @#define SIM = 1
@#endif
@#ifndef GAMMAG
  @#define GAMMAG = 0.05
@#endif
@#ifndef BBAR
  @#define BBAR = 1.66
@#endif
@#ifndef TRBAR
  @#define TRBAR = 0
@#endif
@#ifndef CANON
  @#define CANON = 0
@#endif

// --------------------------- Variables -------------------------------
var C     // consumo
    N     // horas trabajadas
    w     // salario
    rk    // renta del capital privado
    r     // tasa de interés neta de los bonos (de t a t+1)
    Y     // producto
    K     // capital privado (fin de período)
    I     // inversión privada
    KG    // capital público (fin de período)
    IG    // gasto efectivo en inversión pública
    S     // autorizaciones de proyectos de inversión pública
    GB    // gasto público básico
    G     // gasto público total
    tau   // tasa impositiva sobre el producto
    TR    // transferencias de suma fija
    B     // deuda pública (fin de período)
    A     // productividad total de los factores
    gb    // componente exógeno de G^B (en fracción de Y0)
    sa;   // componente exógeno de S (en fracción de Y0)

varexo eps_A   // shock de productividad
       eps_B   // shock al gasto básico
       eps_S;  // shock a las autorizaciones

parameters alpha beta delta_K delta_G gammaG chi theta N_bar
           s_B s_I b_bar tr_bar tau_bar
           rho_tau psi_tau psi_TR rho_A rho_B rho_S reg
           rk0 KY0 CY0 Y0 GB_bar S_bar;

// --------------------------- Calibración -----------------------------
// Baxter y King (1993), llevado a frecuencia trimestral
alpha   = 0.42;                // participación del capital (theta_K)
beta    = 1.065^(-1/4);        // tasa real de 6.5% anual
N_bar   = 0.20;                // horas en el EE (objetivo para theta)
chi     = 0.25;                // Frisch 1/chi = 4 = (1-N)/N de B&K
@#if CANON == 1
  s_B    = 0;
  s_I    = 0;
  gammaG = 0;
  b_bar  = 0;
  tr_bar = 0;
@#else
  s_B    = 0.15;               // G^B/Y   (G/Y = 0.20 en total)
  s_I    = 0.05;               // I^G/Y   (Tabla 1, parte II)
  gammaG = @{GAMMAG};           // theta_G (0.05 en el caso base)
  b_bar  = @{BBAR};            // deuda/producto trimestral (LWY: 1.66)
  tr_bar = @{TRBAR};           // transferencias nulas en el EE
@#endif

// Leeper, Walker y Yang (2010)
delta_K = 0.025;               // depreciación del capital privado
delta_G = 0.02;                // depreciación del capital público

// Regla fiscal (Sims, 2024)
rho_tau = 0;                   // sin suavizamiento: con rho_tau = 0.9 el
                               // sistema deuda-impuesto oscila
reg     = @{REGIMEN};
@#if REGIMEN == 1
  psi_tau = 0;                 // tau fijo
  psi_TR  = 0.10;              // transferencias estabilizan la deuda
@#elseif REGIMEN == 2
  psi_tau = 0.025;             // respuesta de tau a la deuda (Sims)
  psi_TR  = 0;
@#else
  psi_tau = 0;                 // presupuesto equilibrado
  psi_TR  = 0;
@#endif

// Procesos exógenos
rho_A = 0.95;
@#if SIM == 1
  rho_B = 0.90;                // persistencia de los shocks fiscales (LWY)
  rho_S = 0.90;
@#else
  rho_B = 0;                   // experimentos determinísticos de B&K
  rho_S = 0;
@#endif

// Parámetros derivados del estado estacionario de calibración
tau_bar = s_B + s_I + tr_bar + (1/beta - 1)*b_bar;   // presupuesto en EE
rk0     = (1/beta - 1 + delta_K)/(1 - tau_bar);
KY0     = alpha/rk0;
CY0     = 1 - delta_K*KY0 - s_B - s_I;
theta   = (1 - tau_bar)*(1 - alpha)/(CY0*N_bar^(1 + chi));
Y0      = (KY0^alpha*(s_I/delta_G)^gammaG*N_bar^(1 - alpha))^(1/(1 - alpha - gammaG));
GB_bar  = s_B*Y0;
S_bar   = s_I*Y0;

// ----------------------------- Modelo --------------------------------
model;
  // Hogares
  [name = 'Oferta de trabajo']
  theta*N^chi = (1 - tau)*w/C;
  [name = 'Euler del capital']
  1/C = beta*((1 - tau(+1))*rk(+1) + 1 - delta_K)/C(+1);
  [name = 'Euler de los bonos']
  1/C = beta*(1 + r)/C(+1);

  // Firmas
  [name = 'Funcion de produccion']
@#if CANON == 1
  Y = A*K(-1)^alpha*N^(1 - alpha);
@#else
  Y = A*K(-1)^alpha*N^(1 - alpha)*KG(-1)^gammaG;
@#endif
  [name = 'Demanda de trabajo']
  w = (1 - alpha)*Y/N;
  [name = 'Demanda de capital']
  rk = alpha*Y/K(-1);

  // Acumulación y recursos
  [name = 'Capital privado']
  K = (1 - delta_K)*K(-1) + I;
  [name = 'Restriccion de recursos']
  Y = C + I + GB + IG;

  // Gobierno: gasto y rezagos de implementación (LWY)
  [name = 'Gasto total']
  G = GB + IG;
  [name = 'Gasto efectivo en inversion publica']
  IG = (1/@{NLAG})*(S
@#for j in 1:NLAG-1
       + S(-@{j})
@#endfor
       );
  [name = 'Capital publico']
@#if NLAG == 1
  KG = (1 - delta_G)*KG(-1) + S;
@#else
  KG = (1 - delta_G)*KG(-1) + S(-@{NLAG-1});
@#endif

  // Gobierno: presupuesto y reglas fiscales
  [name = 'Presupuesto del gobierno']
  G + TR + r(-1)*B(-1) = tau*Y + B - B(-1);
@#if REGIMEN == 3
  [name = 'Presupuesto equilibrado']
  B = b_bar*Y;
@#else
  [name = 'Regla del impuesto']
  tau = (1 - rho_tau)*tau_bar + rho_tau*tau(-1) + psi_tau*(B(-1)/Y - b_bar);
@#endif
  [name = 'Regla de transferencias']
  TR = Y*(tr_bar - psi_TR*(B(-1)/Y - b_bar));

  // Procesos exógenos
  [name = 'Productividad']
  log(A) = rho_A*log(A(-1)) + eps_A;
  [name = 'Gasto basico']
  GB = GB_bar + Y0*gb;
  gb = rho_B*gb(-1) + eps_B;
  [name = 'Autorizaciones']
  S = S_bar + Y0*sa;
  sa = rho_S*sa(-1) + eps_S;
end;

// ------------------------ Estado estacionario ------------------------
// El bloque privado y fiscal se resuelve en ee_fiscal.m, que también
// sirve para calcular el nuevo estado estacionario tras un cambio
// permanente del gasto (experimentos de previsión perfecta).
steady_state_model;
  A  = 1;
  gb = eps_B/(1 - rho_B);
  sa = eps_S/(1 - rho_S);
  GB = GB_bar + Y0*gb;
  S  = S_bar + Y0*sa;
  IG = S;
  KG = S/delta_G;
  G  = GB + IG;
  [Y, N, K, C, tau, TR, B] = ee_fiscal(G, KG, alpha, beta, delta_K, gammaG, chi, theta, tau_bar, tr_bar, b_bar, psi_tau, rho_tau, psi_TR, reg);
  I  = delta_K*K;
  w  = (1 - alpha)*Y/N;
  rk = alpha*Y/K;
  r  = 1/beta - 1;
end;

// ---------------------------- Simulación -----------------------------
@#if SIM == 1
  shocks;
    var eps_A = 0.01^2;   // TFP sube 1%
    var eps_B = 0.01^2;   // G^B sube 1% del producto de EE
    var eps_S = 0.01^2;   // autorizaciones suben 1% del producto de EE
  end;
  steady;
  stoch_simul(order = 1, irf = 160, nograph, noprint);
@#else
  initval;
    eps_A = 0;
    eps_B = 0;
    eps_S = 0;
  end;
  steady;
  @#if SIM == 2
    endval;
      eps_B = 0.01;       // G^B sube para siempre en 1% del producto inicial
    end;
    steady;
  @#elseif SIM == 3
    shocks;
      var eps_B;
      periods 1:16;       // guerra de 4 años = 16 trimestres
      values 0.01;
    end;
  @#elseif SIM == 4
    endval;
      eps_S = 0.01;       // S sube para siempre en 1% del producto inicial
    end;
    steady;
  @#endif
  perfect_foresight_setup(periods = 400);
  perfect_foresight_solver;
@#endif
