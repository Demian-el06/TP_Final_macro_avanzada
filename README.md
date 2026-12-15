# RBC con gasto e inversión pública

TP final de Macroeconomía Avanzada (Maestría en Economía, UNLP), Grupo 4. Réplica de Baxter y King (1993) con dos regímenes fiscales que parten del mismo estado estacionario:

- **Régimen A (suma fija):** τ fijo, se ajusta el impuesto de suma fija T.
- **Régimen B (distorsivo):** T fijo, se ajusta τ.

## Cómo correrlo

Requiere MATLAB u Octave y Dynare 6 o posterior.

1. Abrir `main.m`.
2. Correrlo (Run). No hace falta cambiar rutas.

Si Dynare no está instalado en `C:\dynare\<versión>`, agregarlo al path antes, por ejemplo `addpath('C:\dynare\6.4\matlab')`.

Genera:

- `resultados/simulaciones.mat`: todas las simulaciones.
- `figuras/resultados.txt`: estado estacionario, multiplicadores y comparación con Baxter y King.
- `figuras/*.png` y `figuras/pdf/*.pdf`: las figuras (`figuras/LEEME_figuras.txt` describe cada una).

Para volver a exportar solo los PDF sin correr Dynare: `exportar_figuras_pdf.m`.

## Archivos principales

- `codigos/rbc_gasto_inversion.mod`: modelo con shocks AR(1) y RBC canónico.
- `codigos/rbc_gasto_inversion_bk.mod`: experimentos de Baxter y King (previsión perfecta).
- El resto de `codigos/` son funciones para correr los modelos, graficar y escribir resultados.

## Parámetros (anuales)

| Parámetro | Valor | |
|---|---|---|
| β | 1/1.065 | tasa real de 6.5% |
| α | 0.42 | participación del capital |
| δ_K, δ_G | 0.10 | depreciación del capital privado y público |
| γ | 0.05 | productividad del capital público (0 en la comparación; 0.10, 0.20 y 0.39 en la extensión) |
| τ̄ | 0.20 | impuesto proporcional inicial (T̄ = 0) |
| G^B/Y, I^G/Y | 0.15, 0.05 | gasto básico e inversión pública |
| N̄ | 0.20 | horas (θ_L = 3.11 se calibra para obtenerlo) |
| ρ_A, ρ_B, ρ_I | 0.90 | persistencia de los shocks |

Los aumentos del gasto en los experimentos son de 1% del producto inicial.
