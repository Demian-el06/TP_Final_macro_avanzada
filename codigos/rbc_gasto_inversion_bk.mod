// RBC con gasto e inversion publica - experimentos de Baxter y King
// Prevision perfecta: en t = 1 el gasto sube por sorpresa (1% del producto
// inicial) y desde ahi se conoce toda su trayectoria.
//   -DCASO=1|2   regimen A o B
//   -DGAM        gamma
//   -DGASTO=1|2  sube el gasto basico (1) o la inversion publica (2)
//   -DDUR        anios que dura el aumento (0 = permanente)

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

// misma calibracion que rbc_gasto_inversion.mod
taubar = 0.20; Nb = 0.20; sGB = 0.15; sGI = 0.05;
rkB  = (1/beta - 1 + deltaK)/(1 - taubar);
kyB  = alpha/rkB;
kgy  = sGI/deltaG;
YB   = (kyB^alpha*kgy^gam*Nb^(1-alpha))^(1/(1-alpha-gam));
CB   = YB - deltaK*kyB*YB - (sGB+sGI)*YB;
thetaL = (1-taubar)*(1-alpha)*YB/Nb*(1-Nb)/CB;
GBss = sGB*YB;
IGss = sGI*YB;
Tbar = GBss + IGss - taubar*YB;

Y0 = YB;
dG = 0.01*Y0;     // una "unidad" de gasto

model;
  thetaL/(1-N) = (1-tau)*w/C;                          // oferta de trabajo
  1/C = beta*((1-tau(+1))*rK(+1) + 1 - deltaK)/C(+1);  // Euler
  Y  = K(-1)^alpha*N^(1-alpha)*KG(-1)^gam;
  rK = alpha*Y/K(-1);
  w  = (1-alpha)*Y/N;
  G  = GB + IG;
  KG = (1-deltaG)*KG(-1) + IG;
  tau*Y + T = GB + IG;                                 // presupuesto del gobierno
@#if CASO == 1
  tau = taubar;   // regimen A
@#else
  T = Tbar;       // regimen B
@#endif
  K  = (1-deltaK)*K(-1) + I;
  Y  = C + I + GB + IG;                                // recursos
end;

// estado estacionario inicial
initval;
  GB = GBss; IG = IGss; G = GBss + IGss; KG = IGss/deltaG;
  rK = rkB; N = Nb; Y = YB; tau = taubar; T = Tbar;
  K = alpha*Y/rK; I = deltaK*K; C = Y - I - GBss - IGss; w = (1-alpha)*Y/N;
end;
steady(solve_algo=2, maxit=500);

@#if DUR == 0
// aumento permanente: steady calcula el nuevo estado estacionario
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
// aumento transitorio de DUR anios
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
