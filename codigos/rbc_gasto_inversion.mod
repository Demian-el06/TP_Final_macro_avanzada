// RBC con gasto e inversion publica - shocks AR(1)
// Opciones al llamar a dynare:
//   -DCASO=1 regimen A (tau fijo, se ajusta T)   -DCASO=2 regimen B (T fijo, se ajusta tau)
//   -DGAM    productividad del capital publico (gamma)
//   -DCANON=1 RBC canonico, sin gobierno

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

// Calibracion anual de Baxter y King (1993)
beta   = 1/1.065;
alpha  = 0.42;
deltaK = 0.10;
deltaG = 0.10;
rhoA   = 0.90;
rhoB   = 0.90;
rhoI   = 0.90;
Nb     = 0.20;
@#if CANON == 1
gam    = 0;
taubar = 0;
sGB    = 0;
sGI    = 0;
@#else
gam    = @{GAM};
taubar = 0.20;
sGB    = 0.15;   // GB/Y
sGI    = 0.05;   // IG/Y
@#endif

// estado estacionario (es el mismo en A y B); thetaL sale de N = 0.2
rkB  = (1/beta - 1 + deltaK)/(1 - taubar);
kyB  = alpha/rkB;
kgy  = sGI/deltaG;
YB   = (kyB^alpha*kgy^gam*Nb^(1-alpha))^(1/(1-alpha-gam));
CB   = YB - deltaK*kyB*YB - (sGB+sGI)*YB;
thetaL = (1-taubar)*(1-alpha)*YB/Nb*(1-Nb)/CB;
GBss = sGB*YB;
IGss = sGI*YB;
Tbar = GBss + IGss - taubar*YB;   // da 0

model;
  thetaL/(1-N) = (1-tau)*w/C;                          // oferta de trabajo
  1/C = beta*((1-tau(+1))*rK(+1) + 1 - deltaK)/C(+1);  // Euler
@#if CANON == 1
  Y  = A*K(-1)^alpha*N^(1-alpha);
@#else
  Y  = A*K(-1)^alpha*N^(1-alpha)*KG(-1)^gam;
@#endif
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
  log(A)  = rhoA*log(A(-1)) + eA;
@#if CANON == 1
  GB = 0;
  IG = 0;
@#else
  log(GB) = (1-rhoB)*log(GBss) + rhoB*log(GB(-1)) + eB;
  log(IG) = (1-rhoI)*log(IGss) + rhoI*log(IG(-1)) + eI;
@#endif
end;

steady_state_model;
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
