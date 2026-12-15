// =====================================================================
// RBC CON GASTO E INVERSION PUBLICA - EXPERIMENTOS DE BAXTER Y KING
// Mismas ecuaciones que rbc_gasto_inversion.mod, pero sin incertidumbre:
// en t = 1 el gasto sube por sorpresa y desde ahi todos saben como sigue
// (prevision perfecta).
//
//   -DCASO=1|2   Regimen A (suma fija: tau fijo, T se ajusta) o
//                regimen B (distorsivo: T fijo, tau se ajusta)
//   -DGAM=0.05   productividad del capital publico
//   -DGASTO=1|2  sube el gasto basico (1) o la inversion publica (2)
//   -DDUR=0|T    0 = para siempre ; T = durante T anios
// El aumento es de 1% del producto inicial (una "unidad" en BK).
// Los dos regimenes parten del mismo estado estacionario (tau = 0.2, T = 0).
// =====================================================================
@#ifndef CASO
@#define CASO = 1
@#endif
@#ifndef GAM
@#define GAM = 0.05
@#endif
@#ifndef GASTO
@#define GASTO = 1
@#endif
@#ifndef DUR
@#define DUR = 0
@#endif

var C N Y K I w rK KG G T tau;
varexo GB IG;

parameters beta alpha gam deltaK deltaG thetaL GBss IGss
           taubar Tbar Nb sGB sGI rkB kyB kgy YB CB Y0 dG;

beta   = 1/1.065;
alpha  = 0.42;
gam    = @{GAM};
deltaK = 0.10;
deltaG = 0.10;

// Calibracion (igual que en rbc_gasto_inversion.mod)
taubar = 0.20; Nb = 0.20; sGB = 0.15; sGI = 0.05;
rkB  = (1/beta - 1 + deltaK)/(1 - taubar);
kyB  = alpha/rkB;
kgy  = sGI/deltaG;
YB   = (kyB^alpha*kgy^gam*Nb^(1-alpha))^(1/(1-alpha-gam));
CB   = YB - deltaK*kyB*YB - (sGB+sGI)*YB;
thetaL = (1-taubar)*(1-alpha)*YB/Nb*(1-Nb)/CB;
GBss = sGB*YB;
IGss = sGI*YB;
Tbar = GBss + IGss - taubar*YB;   // = 0 con la calibracion de BK

Y0 = YB;          // mismo estado estacionario inicial en los dos regimenes
dG = 0.01*Y0;     // tamanio del aumento del gasto

model;
  thetaL/(1-N) = (1-tau)*w/C;                                // 1) trabajo
  1/C = beta*((1-tau(+1))*rK(+1) + 1 - deltaK)/C(+1);        // 2) Euler
  Y  = K(-1)^alpha*N^(1-alpha)*KG(-1)^gam;                   // 3) produccion (A = 1)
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
end;

// ---------- Estado estacionario inicial (el mismo en A y B) ----------
initval;
  GB = GBss; IG = IGss; G = GBss + IGss; KG = IGss/deltaG;
  rK = rkB; N = Nb; Y = YB; tau = taubar; T = Tbar;
  K = alpha*Y/rK; I = deltaK*K; C = Y - I - GBss - IGss; w = (1-alpha)*Y/N;
end;
steady(solve_algo=2, maxit=500);

@#if DUR == 0
// ---------- Aumento permanente: nuevo estado estacionario ----------
// Los valores de las endogenas son solo el punto de partida; "steady"
// calcula el nuevo estado estacionario.
endval;
@#if GASTO == 1
  GB = GBss + dG; IG = IGss; KG = IGss/deltaG;
@#else
  GB = GBss; IG = IGss + dG; KG = (IGss + dG)/deltaG;
@#endif
  G = GBss + IGss + dG;
  rK = rkB; N = Nb; Y = YB; tau = taubar; T = Tbar;
  K = alpha*Y/rK; I = deltaK*K; C = Y - I - GBss - IGss; w = (1-alpha)*Y/N;
end;
steady(solve_algo=2, maxit=500);
@#else
// ---------- Aumento por DUR anios (despues vuelve todo a como estaba) ----
shocks;
@#if GASTO == 1
  var GB; periods 1:@{DUR}; values (GBss + dG);
@#else
  var IG; periods 1:@{DUR}; values (IGss + dG);
@#endif
end;
@#endif

perfect_foresight_setup(periods=300);
perfect_foresight_solver;
