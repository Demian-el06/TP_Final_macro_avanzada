# TP final — Macroeconomía Avanzada (Maestría en Economía, UNLP)

**RBC con gasto público, inversión pública productiva, deuda y rezagos de implementación**

Modelo RBC trimestral que combina:

- **Hogares** de Sims (2024): utilidad logarítmica en el consumo, desutilidad isoelástica del trabajo y bonos del gobierno (deuda en el mercado local).
- **Política fiscal** de Baxter y King (1993): un único impuesto proporcional sobre el producto, transferencias de suma fija, gasto público básico e inversión pública que acumula capital público productivo.
- **Rezagos de implementación** de Leeper, Walker y Yang (2010): el gobierno autoriza proyectos, el gasto se ejecuta a lo largo de N trimestres y el capital público recién es productivo al terminar el proyecto.

La derivación completa del modelo (condiciones de primer orden, equilibrio, estado estacionario y ecuaciones para Dynare) está en el anexo matemático del trabajo.

---

## Cómo correr todo

### Requisitos

- **MATLAB** (R2018b o posterior) o **GNU Octave** (7 o posterior).
- **Dynare** 6 o posterior ([descarga](https://www.dynare.org/download/)). Probado con Dynare 6.0 en Octave 8.4.

### Pasos

1. Descargar o clonar este repositorio en cualquier carpeta.
2. Abrir MATLAB u Octave.
3. Abrir `main.m` y apretar **Run** (o escribir en la consola `run('ruta/al/repo/main.m')`).

No hace falta cambiar ninguna ruta: `main.m` trabaja con rutas relativas a su propia ubicación. Si Dynare no está en el path, `main.m` lo busca en las carpetas de instalación habituales (`C:\dynare\<versión>\matlab` en Windows, `/Applications/Dynare/<versión>/matlab` en macOS, `/usr/lib/dynare/matlab` en Linux) y agrega la versión más nueva que encuentre. Si está instalado en otro lugar, agregarlo a mano antes de correr:

```matlab
addpath('C:\dynare\7.2\matlab')
```

La corrida completa tarda menos de un minuto.

### Qué produce

| Salida | Contenido |
|---|---|
| `resultados/*.mat` | Resultados de cada experimento (IRFs o simulaciones de previsión perfecta) |
| `resultados/multiplicadores.csv` | Multiplicadores del modelo y valores de los papers |
| `figuras/*.pdf` | Figuras en PDF vectorial |

### Solo las figuras

`exportar_figuras.m` genera todas las figuras en PDF a partir de los resultados guardados, sin volver a correr Dynare. `main.m` lo llama al final, pero también se puede correr solo una vez que `main.m` terminó al menos una vez. Para ver las figuras en pantalla además de guardarlas, cambiar `ver_figuras = 'on'` al principio del script.

---

## Estructura del repositorio

```
main.m                      Corre todo: experimentos, tabla y figuras
exportar_figuras.m          Genera las figuras en PDF a partir de resultados/
codigos/
  modelo_fiscal.mod         Modelo en Dynare (con opciones del macroprocesador)
  ee_fiscal.m               Estado estacionario (lo llama el .mod)
  lista_experimentos.m      Lista de experimentos que corre main.m
  correr_modelo.m           Corre un experimento y guarda los resultados
  tabla_multiplicadores.m   Calcula los multiplicadores y escribe el CSV
  trayectoria.m             Extrae respuestas en las unidades de los gráficos
  figura_paneles.m          Arma una figura de varios paneles
  guardar_pdf.m             Guarda una figura en PDF (MATLAB u Octave)
  agregar_dynare.m          Busca Dynare y lo agrega al path
resultados/                 Salidas numéricas (se generan al correr)
figuras/                    Figuras en PDF (se generan al correr)
```

### Opciones del modelo

`modelo_fiscal.mod` se corre con distintas opciones del macroprocesador de Dynare (`-D...`), que define `codigos/lista_experimentos.m`:

| Opción | Valores | Significado |
|---|---|---|
| `NLAG` | 1, 4, 12 | Trimestres que tarda un proyecto en ser productivo (1 = sin rezago) |
| `REGIMEN` | 1, 2, 3 | 1 = suma fija; 2 = impuesto distorsivo con deuda; 3 = presupuesto equilibrado |
| `SIM` | 1, 2, 3, 4 | 1 = IRFs; 2 = G^B permanente; 3 = guerra de 16 trimestres; 4 = inversión pública permanente |
| `GAMMAG` | 0, 0.05, 0.10 | Productividad del capital público |
| `BBAR` | 0, 1.66 | Deuda / producto trimestral de estado estacionario |
| `TRBAR` | 0, −0.2 | Transferencias / producto de estado estacionario |
| `CANON` | 0, 1 | 1 = RBC canónico sin gobierno |

Para correr una sola variante a mano, desde la carpeta `codigos/`:

```matlab
dynare modelo_fiscal.mod -DNLAG=12 -DREGIMEN=2 -DSIM=1
```

---

## Experimentos y figuras

| Figura | Experimento |
|---|---|
| `fig1_bk_gasto_permanente.pdf` | Réplica de Baxter y King: aumento permanente de G^B, suma fija vs. presupuesto equilibrado |
| `fig2_bk_guerra.pdf` | Réplica de Baxter y King: guerra de 4 años, suma fija vs. presupuesto equilibrado |
| `fig3_bk_inversion_publica.pdf` | Réplica de Baxter y King: aumento permanente de la inversión pública, capital público productivo vs. improductivo |
| `fig4_tfp_canonico_vs_modelo.pdf` | Mismo shock (TFP +1%) en el RBC canónico y en el modelo base |
| `fig5_rezagos_suma_fija.pdf` | Shock a las autorizaciones con N = 1, 4 y 12 trimestres (suma fija) |
| `fig6_rezagos_financiamiento.pdf` | Rezagos y financiamiento: suma fija vs. impuesto distorsivo con deuda |
| `fig7_rezagos_productividad.pdf` | Productividad del capital público (γ = 0, 0.05 y 0.10) con rezagos y deuda |
| `fig8_gasto_basico.pdf` | Shock al gasto básico en el modelo base: suma fija vs. distorsivo con deuda |

**Unidades.** Las respuestas de producto, consumo, inversión y gasto se miden en *unidades del shock* (como las "commodity units" de Baxter y King): el desvío en niveles dividido por el 1% del producto de estado estacionario, que es el tamaño de todos los shocks fiscales. Las horas y el capital público se miden en desvío porcentual, la tasa impositiva en puntos porcentuales y la deuda en puntos del PBI anual.

### Réplica de Baxter y King (1993)

Multiplicadores del modelo (sin rezago, sin deuda) comparados con el paper:

| Experimento | Medida | Modelo | Baxter y King |
|---|---|---|---|
| G^B permanente, suma fija | Y, primer año | 0.85 | 0.86 |
| G^B permanente, suma fija | Y, largo plazo | 1.06 | 1.16 |
| G^B permanente, sin impuesto distorsivo | Y, largo plazo | 1.14 | 1.20 |
| G^B permanente, presupuesto equilibrado | Y, largo plazo | −1.12 | −1.10 |
| Guerra de 4 años, suma fija | Y, primer año | 0.57 | 0.56 |
| Inversión pública permanente, γ = 0.05 | Y, largo plazo | 2.31 | 2.64 |
| Inversión pública permanente, γ = 0.10 | Y, largo plazo | 3.58 | 4.12 |

El "primer año" es el promedio de los trimestres 1 a 4, comparable con el impacto anual del paper. Las diferencias de largo plazo vienen sobre todo de que Baxter y King incluyen crecimiento tendencial, que eleva la participación de la inversión en el producto; este modelo no lo incluye.

---

## Calibración (trimestral)

| Parámetro | Valor | Fuente |
|---|---|---|
| α (participación del capital) | 0.42 | Baxter y King |
| β | 1.065^(−1/4) ≈ 0.984 | Baxter y King: tasa real de 6.5% anual |
| N̄ (horas de EE) | 0.20 | Baxter y King; θ se calibra para obtenerlo |
| χ (inversa de la elasticidad de Frisch) | 0.25 | Frisch = 4, la de Baxter y King con N̄ = 0.2 |
| G^B / Y | 0.15 | Baxter y King (G/Y = 0.20 en total) |
| I^G / Y | 0.05 | Baxter y King |
| γ (productividad del capital público) | 0.05 | Baxter y King (= I^G/Y) |
| TR / Y | 0 | Baxter y King |
| τ̄ | G/Y + r̄·B/Y ≈ 0.226 | Presupuesto de EE |
| δ_K | 0.025 | Leeper, Walker y Yang |
| δ_G | 0.02 | Leeper, Walker y Yang |
| B / Y (trimestral) | 1.66 (≈ 41% del PBI anual) | Leeper, Walker y Yang |
| N (rezago) | 12 trimestres | Leeper, Walker y Yang |
| ρ_S, ρ_B (persistencia de los shocks fiscales) | 0.9 | Leeper, Walker y Yang |
| ψ_τ (respuesta del impuesto a la deuda) | 0.025 | Sims |
| ρ_τ (suavizamiento del impuesto) | 0 | Con 0.9 el sistema deuda-impuesto oscila |
| ψ_TR (respuesta de las transferencias, régimen de suma fija) | 0.10 | No afecta las asignaciones (equivalencia ricardiana) |
| ρ_A | 0.95 | Valor estándar |

---

## Problemas frecuentes

- **"No se encontró Dynare"**: agregar la carpeta `matlab` de Dynare al path (ver arriba).
- **Un experimento falla**: cambiar `mostrar_dynare = true` al principio de `main.m` para ver la salida completa de Dynare.
- **Las figuras no se generan en Octave sin entorno gráfico**: correr `graphics_toolkit('gnuplot')` antes de `main.m`.

## Referencias

- Baxter, M. y R. King (1993). "Fiscal Policy in General Equilibrium." *American Economic Review* 83(3): 315–334.
- Leeper, E., T. Walker y S.-C. Yang (2010). "Government Investment and Fiscal Stimulus." *Journal of Monetary Economics* 57(8): 1000–1012.
- Sims, E. (2024). "Fiscal Policy in the RBC Model." Notas de Graduate Macro Theory II, University of Notre Dame.
