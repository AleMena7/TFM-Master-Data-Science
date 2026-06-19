# Funciones compartidas — modelos de predicción de KJc

# Split por bloques de temperatura van juntos a train o a test
split_temperatura <- function(df, prop_test = 0.25, semilla = 7) {
  set.seed(semilla)
  temps      <- unique(df[["Test Temperature [C]"]])
  n_test     <- max(1, round(prop_test * length(temps)))
  temps_test <- sample(temps, size = n_test)
  list(
    train = df[!(df[["Test Temperature [C]"]] %in% temps_test), ],
    test  = df[df[["Test Temperature [C]"]] %in% temps_test,  ]
  )
}

# Encoding categórico ajustado en train, aplicado a train y test
# Detecta automáticamente las columnas character en predictors
# Retorna list(train, test, niveles) —
# niveles necesarios para predecir en nuevos datos (Fase 2)
encode_categoricas <- function(df_train, df_test, predictors) {
  cat_cols <- predictors[vapply(predictors,
                                function(f) is.character(df_train[[f]]),
                                logical(1))]
  niveles <- lapply(cat_cols, function(col) sort(unique(na.omit(df_train[[col]]))))
  names(niveles) <- cat_cols
  codificar <- function(df) {
    for (col in cat_cols) df[[col]] <- as.integer(factor(df[[col]], levels = niveles[[col]]))
    df
  }
  list(train = codificar(df_train), test = codificar(df_test), niveles = niveles)
}

# Preparar DMatrix para XGBoost
# - Encoding categórico ajustado en train (via encode_categoricas)
# - NaN se conservan: XGBoost los gestiona nativamente
prepare_xgb <- function(df_train, df_test, predictors, target) {
  enc <- encode_categoricas(df_train, df_test, predictors)
  list(
    dtrain  = xgb.DMatrix(as.matrix(enc$train[, predictors, drop = FALSE]),
                          label = enc$train[[target]], missing = NA),
    dtest   = xgb.DMatrix(as.matrix(enc$test[, predictors, drop = FALSE]),
                          label = enc$test[[target]], missing = NA),
    y_test  = enc$test[[target]]
  )
}

# K-fold CV agrupado por bloques de temperatura (no por filas individuales).
# Cada temperatura única se asigna completa a un solo fold. No se mezclan
# réplicas de la misma temperatura entre train y validación.
# Retorna una lista de k elementos: cada elemento es un vector
# de índices de fila que actúan como conjunto de validación en ese fold.
crear_folds_temperatura <- function(df, k = 10, semilla = 7) {
  set.seed(semilla)
  temps <- unique(df[["Test Temperature [C]"]])
  k     <- min(k, length(temps))
  asig  <- sample(rep(seq_len(k), length.out = length(temps)))
  names(asig) <- temps
  lapply(seq_len(k), function(fold) {
    which(df[["Test Temperature [C]"]] %in% names(asig[asig == fold]))
  })
}

# Evaluación: MAE y RMSE en test
evaluar <- function(y_real, y_pred, nombre = "") {
  mae  <- mean(abs(y_pred - y_real))
  rmse <- sqrt(mean((y_pred - y_real)^2))
  cat(sprintf("%-25s  MAE: %6.2f  |  RMSE: %6.2f  [MPa*m^0.5]\n", nombre, mae, rmse))
  invisible(list(mae = mae, rmse = rmse))
}
