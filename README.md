# Predicción de T₀ en aceros de vasija de reactores nucleares mediante Machine Learning

## Resumen

La realización de este Trabajo Fin de Máster consiste en el desarrollo de modelos para la estimación indirecta de la temperatura de referencia T₀ de la Master Curve en aceros de vasijas de reactores nucleares. La fragilización de estos materiales bajo irradiación neutrónica desplaza la temperatura de transición dúctil-frágil hacia valores más elevados, comprometiendo los márgenes de seguridad frente a la fractura, y su cuantificación experimental resulta costosa y destructiva.

Se desarrollan dos modelos independientes, uno para material irradiado y otro para material no irradiado que predicen la mediana condicional de la tenacidad de fractura equivalente 1T KJc. A partir de esas predicciones, se estima T₀ aplicando el ajuste por Máxima Verosimilitud Multitemperatura de la Master Curve (ASTM E1921-22). Los valores estimados se comparan con T₀ experimentales y se analiza la importancia de variables para verificar que los modelos capturan los mecanismos físicos de fragilización conocidos.

**Palabras clave:** Master Curve · T₀ · acero de vasija · fragilización · irradiación · XGBoost · KJc · fluencia neutrónica · Máxima Verosimilitud

---

## Estructura del repositorio

| Archivo | Descripción |
|---|---|
| `modelo_KJc_irradiado.ipynb` | Fase 1 — modelos rpart (baseline) y XGBoost para predecir KJc en material irradiado. El modelo ganador se evalúa mediante análisis SHAP y se usa para la exportación LOO hacia Fase 2. |
| `modelo_KJc_no_irradiado.ipynb` | Fase 1 — ídem para material no irradiado. Sin fluencia ni Reactor Type como predictores. |
| `estimacion_T0_irradiado.ipynb` | Fase 2 — estimación de T₀ por MML sobre las predicciones de KJc irradiado. Incluye análisis PFI sobre T₀. |
| `estimacion_T0_no_irradiado.ipynb` | Fase 2 — ídem para material no irradiado. |
| `utils.R` | Funciones auxiliares compartidas: split por temperatura, encoding de categóricas, construcción de DMatrix, validación cruzada agrupada y métricas de evaluación. |

---

## Entorno de desarrollo

Todo el código está escrito en **R**, lenguaje empleado en el Máster Universitario en Ciencia de Datos de la UIMP-UC para los modelos de machine learning desarrollados en este trabajo.

```r
install.packages(c("xgboost", "rpart", "shapviz", "ggplot2"))
```

---

## Datos

Los datasets utilizados en este trabajo no pueden estar en abierto y no se incluyen en este repositorio. Los notebooks documentan íntegramente el preprocesado, las decisiones metodológicas y los resultados obtenidos.
