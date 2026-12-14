// =====================================================================
// RBC CON GASTO E INVERSION PUBLICA - VERSION CON SHOCKS AR(1)
// Son las ecuaciones de modelo_rbc_gasto_inversion_publica.tex.
//
// Un solo modelo con dos impuestos: proporcional (tau) y de suma fija (T).
// Los dos regimenes parten del mismo estado estacionario (tau = 0.2, T = 0)
// y solo difieren en que impuesto se ajusta cuando cambia el gasto:
//   -DCASO=1   Regimen A (suma fija): tau fijo, T se ajusta
//   -DCASO=2   Regimen B (distorsivo): T fijo, tau se ajusta
//   -DGAM=0.05 productividad del capital publico (gamma)
//   -DCANON=1  RBC canonico: sin gobierno (sin gasto ni impuestos)
//
// Shocks: productividad (eA), gasto basico (eB) e inversion publica (eI),
// todos AR(1) en logaritmos. Se resuelve linealizando (primer orden).
// =====================================================================
@#ifndef CASO
@#define CASO = 1
@#endif
@#ifndef GAM
@#define GAM = 0.05
@#endif
@#ifndef CANON
@#define CANON = 0
@#endif

var C N Y K I w rK KG G GB IG T tau A;
@#if CANON == 1
varexo eA;
@#else
varexo eA eB eI;
@#endif

parameters beta alpha gam deltaK deltaG thetaL rhoA rhoB rhoI GBss IGss
           taubar Tbar Nb sGB sGI rkB kyB kgy YB CB;

// ---------------- Parametros (Baxter y King 1993, datos anuales) -------
beta   = 1/1.065;   // tasa real de 6.5% anual
alpha  = 0.42;      // parte del capital en el producto
deltaK = 0.10;      // depreciacion del capital privado
deltaG = 0.10;      // depreciacion del capital publico
rhoA   = 0.90;      // persistencia de los shocks
rhoB   = 0.90;
rhoI   = 0.90;
Nb     = 0.20;      // horas de estado estacionario
@#if CANON == 1
gam    = 0;         // sin gobierno
taubar = 0;
sGB    = 0;
sGI    = 0;
@#else
gam    = @{GAM};    // productividad del capital publico
taubar = 0.20;      // impuesto proporcional de estado estacionario
sGB    = 0.15;      // GB/Y
sGI    = 0.05;      // IG/Y
@#endif

// Calibracion: thetaL y el nivel del gasto se eligen para que en estado
// estacionario N = 0.2, GB/Y = 0.15, IG/Y = 0.05 y tau = 0.2 (como en BK).
// Con estos valores T = 0: todo el gasto se paga con tau. El estado
// estacionario es el mismo en los dos regimenes.
rkB  = (1/beta - 1 + deltaK)/(1 - taubar);
kyB  = alpha/rkB;
kgy  = sGI/deltaG;
YB   = (kyB^alpha*kgy^gam*Nb^(1-alpha))^(1/(1-alpha-gam));
CB   = YB - deltaK*kyB*YB - (sGB+sGI)*YB;
thetaL = (1-taubar)*(1-alpha)*YB/Nb*(1-Nb)/CB;
GBss = sGB*YB;
IGss = sGI*YB;
Tbar = GBss + IGss - taubar*YB;   // = 0 con la calibracion de BK

model;
  thetaL/(1-N) = (1-tau)*w/C;                                // 1) trabajo
  1/C = beta*((1-tau(+1))*rK(+1) + 1 - deltaK)/C(+1);        // 2) Euler
@#if CANON == 1
  Y  = A*K(-1)^alpha*N^(1-alpha);                            // 3) produccion
@#else
  Y  = A*K(-1)^alpha*N^(1-alpha)*KG(-1)^gam;                 // 3) produccion
@#endif
  rK = alpha*Y/K(-1);                                        // 4) demanda de capital
  w  = (1-alpha)*Y/N;                                        // 5) demanda de trabajo
  G  = GB + IG;                                              // 6) gasto total
  KG = (1-deltaG)*KG(-1) + IG;                               // 7) capital publico
  tau*Y + T = GB + IG;                                       // 8) presupuesto del gobierno
@#if CASO == 1
  tau = taubar;                                              // 9) regimen A: tau fijo
@#else
  T = Tbar;                                                  // 9) regimen B: T fijo
@#endif
  K  = (1-deltaK)*K(-1) + I;                                 // 10) capital privado
  Y  = C + I + GB + IG;                                      // 11) recursos
  log(A)  = rhoA*log(A(-1)) + eA;                            // 12) productividad
@#if CANON == 1
  GB = 0;                                                    // sin gasto publico
  IG = 0;
@#else
  log(GB) = (1-rhoB)*log(GBss) + rhoB*log(GB(-1)) + eB;      // 13) gasto basico
  log(IG) = (1-rhoI)*log(IGss) + rhoI*log(IG(-1)) + eI;      // 14) inversion publica
@#endif
end;

steady_state_model;
  // Mismo estado estacionario en los dos regimenes (formulas del documento)
  A   = 1; GB = GBss; IG = IGss; G = GBss + IGss;
  KG  = IGss/deltaG;
  tau = taubar;
  T   = Tbar;
  rK  = rkB;
  N   = Nb;
  Y   = YB;
  K   = alpha*Y/rK;
  I   = deltaK*K;
  C   = Y - I - GBss - IGss;
  w   = (1-alpha)*Y/N;
end;

shocks;
  var eA = 0.01^2;
@#if CANON == 0
  var eB = 0.01^2;
  var eI = 0.01^2;
@#endif
end;

steady;
check;
stoch_simul(order=1, irf=100, nograph, noprint) Y C I N w rK K KG GB IG T tau;
