# RBC con gasto e inversión pública

TP final de Macroeconomía Avanzada (Maestría en Economía, UNLP). Modelo RBC anual con gasto público básico, inversión pública que acumula capital público productivo y dos impuestos: uno proporcional sobre el ingreso (τ) y uno de suma fija (T). Las ecuaciones están en `modelo_rbc_gasto_inversion_publica.tex`.

Los dos regímenes fiscales parten del mismo estado estacionario (τ = 0.2, T = 0) y solo difieren en qué impuesto se ajusta cuando cambia el gasto:

- **Régimen A (suma fija):** τ queda fijo y T se ajusta.
- **Régimen B (distorsivo):** T queda fijo y τ se ajusta.

## Cómo correr todo

Requisitos: MATLAB u Octave, y Dynare 6 o posterior ([descarga](https://www.dynare.org/download/)).

1. Abrir `main.m` en MATLAB u Octave.
2. Apretar **Run**.

No hace falta cambiar rutas. Si Dynare no está en el path, `main.m` lo busca en las carpetas de instalación habituales (por ejemplo `C:\dynare\<versión>\matlab`). Si está en otro lugar, agregarlo antes con `addpath('C:\dynare\7.2\matlab')`.

La corrida tarda menos de un minuto y genera:

| Salida | Contenido |
|---|---|
| `resultados/simulaciones.mat` | Todas las simulaciones |
| `figuras/resultados.txt` | Resumen numérico: estado estacionario, multiplicadores y comparación con Baxter y King |
| `figuras/*.png` | Las 10 figuras en PNG |
| `figuras/pdf/*.pdf` | Las mismas figuras en PDF vectorial |
| `figuras/LEEME_figuras.txt` | Cómo leer cada figura |

**Solo las figuras en PDF:** una vez que `main.m` corrió, `exportar_figuras_pdf.m` vuelve a generar los PDF a partir de `resultados/simulaciones.mat` sin correr Dynare.

## Archivos

```
main.m                          Corre todo
exportar_figuras_pdf.m          Exporta las figuras en PDF
codigos/
  rbc_gasto_inversion.mod       Modelo con shocks AR(1) (-DCASO, -DGAM, -DCANON)
  rbc_gasto_inversion_bk.mod    Experimentos de Baxter y King, previsión perfecta
                                (-DCASO, -DGAM, -DGASTO, -DDUR)
  correr_estocastico.m          Corre el modelo AR(1) y devuelve las IRFs
  correr_bk.m                   Corre un experimento de Baxter y King
  graficar_todo.m               Arma las 10 figuras (PNG o PDF)
  graficar_gamma.m              Figura de la extension con distintos gamma (fig10)
  leyenda_abajo.m               Leyenda unica debajo de los paneles
  graficar_irf.m, graficar_bk.m Figuras de cada tipo
  guardar_figura.m              Guarda en PNG o PDF según la extensión
  escribir_resultados.m         Escribe resultados.txt
  nueva_figura.m, limpiar_dynare.m, agregar_dynare.m   Auxiliares
```

## Experimentos

- **Shocks AR(1)** (ρ = 0.9): productividad (regímenes A y B y RBC canónico sin gobierno), gasto básico e inversión pública (γ = 0.05 y γ = 0).
- **Baxter y King** (previsión perfecta): aumentos del gasto básico o de la inversión pública de 1% del producto inicial, permanentes, por 4 años y por 1 año, en los dos regímenes; más la tabla de multiplicadores de impacto según la duración del aumento.
- **Extensión propia** (previsión perfecta): aumento permanente de la inversión pública con γ ∈ {0, 0.05, 0.10, 0.20, 0.39} en los dos regímenes (figura `fig10_gamma` y Parte 3 de `resultados.txt`).

## Calibración (anual, Baxter y King 1993)

| Parámetro | Valor |
|---|---|
| β | 1/1.065 (tasa real de 6.5%) |
| α | 0.42 |
| δ_K, δ_G | 0.10 |
| γ | 0.05 (0 en la comparación) |
| τ̄ | 0.20 |
| G^B/Y, I^G/Y | 0.15, 0.05 |
| N̄ | 0.20 (θ_L se calibra para obtenerlo) |
| ρ_A, ρ_B, ρ_I | 0.90 |
