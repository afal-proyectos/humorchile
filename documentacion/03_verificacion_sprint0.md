# Verificación de carga — Sprint 0 (HU0.8)

> Consultas de solo lectura para comprobar las relaciones y los datos cargados de `FVM2026` y `FVM2025`.
> Archivo SQL: `app/esquema_db/consultas_verificacion.sql`.
> No modifica datos y no es una migración.

## Cómo ejecutar

1. Abrir **SQL Editor** en Supabase.
2. Ejecutar cada consulta (`Q1` a `Q4`) por separado.
3. Registrar los resultados obtenidos en la sección final de este documento.

## Resultados esperados

### Q1 — Resumen por edición

| id_edicion_festival | num_edicion_festival | dia_inicio | dia_termino | presentaciones |
|---|---:|---|---|---:|
| `FVM2026` | 65 | 2026-02-22 | 2026-02-27 | 6 |
| `FVM2025` | 64 | 2025-02-23 | 2025-03-01 | 6 |

### Q2 — Detalle completo por presentación

Debe devolver **12 filas**, una por presentación, con:

- festival y edición;
- fecha;
- elenco de humor e integrantes;
- animadores e integrantes;
- premios (o `Sin premios`);
- estado de completada, duración, videoregistro y URL de YouTube.

### Q3 — Premios por presentación

Debe devolver **22 filas**:

- 21 filas con premio (`Gaviota de Plata` / `Gaviota de Oro`);
- 1 fila para George Harris con `Sin premio` y cantidad `0`.

### Q4 — Totales de control

| presentaciones | premios | presentaciones_sin_premio | presentaciones_no_completadas | integrantes_humor | integrantes_animadores |
|---:|---:|---:|---:|---:|---:|
| 12 | 21 | 1 | 2 | 12 | 2 |

## Resultados obtenidos

Ejecutadas en el SQL Editor de Supabase el **29-12-2026**. Todos los resultados coinciden con lo esperado.

### Q1 — Resumen por edición

| id_edicion_festival | nombre_festival | num_edicion_festival | dia_inicio | dia_termino | presentaciones |
|---|---|---:|---|---|---:|
| FVM2026 | Festival Internacional de la Canción de Viña del Mar | 65 | 2026-02-22 | 2026-02-27 | 6 |
| FVM2025 | Festival Internacional de la Canción de Viña del Mar | 64 | 2025-02-23 | 2025-03-01 | 6 |

### Q2 — Detalle completo por presentación

| id_presentacion | id_edicion_festival | nombre_festival | fecha_presentacion | nombre_elenco_humor | tipo_elenco_humor | integrantes_humor | animadores | premios | completada | duracion | videoregistro | url_youtube |
|---:|---|---|---|---|---|---|---|---|---|---|---|---|
| 12 | FVM2025 | Festival Internacional de la Canción de Viña del Mar | 2025-02-23 | George Harris | Individual | George Harris | Karen Doggenweiler, Rafael Araneda | Sin premios | false | 00:49:00 | Completo | https://youtu.be/i_qWq7R5Exs |
| 11 | FVM2025 | Festival Internacional de la Canción de Viña del Mar | 2025-02-24 | Chiqui Aguayo | Individual | Chiqui Aguayo | Karen Doggenweiler, Rafael Araneda | Gaviota de Oro x1, Gaviota de Plata x1 | true | 01:07:00 | Completo | https://youtu.be/wc1GCnLAKjs |
| 10 | FVM2025 | Festival Internacional de la Canción de Viña del Mar | 2025-02-26 | Edo Caroe | Individual | Edo Caroe | Karen Doggenweiler, Rafael Araneda | Gaviota de Oro x1, Gaviota de Plata x1 | true | 01:19:00 | Completo | https://youtu.be/h_n4mC02nNw |
| 9 | FVM2025 | Festival Internacional de la Canción de Viña del Mar | 2025-02-27 | Juan Pablo López | Individual | Juan Pablo López | Karen Doggenweiler, Rafael Araneda | Gaviota de Oro x1, Gaviota de Plata x1 | true | 01:07:00 | Completo | https://youtu.be/7SgQn6UHQMw |
| 8 | FVM2025 | Festival Internacional de la Canción de Viña del Mar | 2025-02-28 | Pam Pam | Individual | Pam Pam | Karen Doggenweiler, Rafael Araneda | Gaviota de Plata x1 | true | 00:50:00 | Completo | https://youtu.be/R1L1Cj5u7Gg |
| 7 | FVM2025 | Festival Internacional de la Canción de Viña del Mar | 2025-03-01 | Pedro Ruminot | Individual | Pedro Ruminot | Karen Doggenweiler, Rafael Araneda | Gaviota de Oro x1, Gaviota de Plata x1 | true | 01:35:00 | Completo | https://youtu.be/55da6L425cs |
| 6 | FVM2026 | Festival Internacional de la Canción de Viña del Mar | 2026-02-22 | Stefan Kramer | Individual | Stefan Kramer | Karen Doggenweiler, Rafael Araneda | Gaviota de Oro x1, Gaviota de Plata x1 | true | 01:32:00 | Completo | https://youtu.be/ZPFoeH_X3YI |
| 5 | FVM2026 | Festival Internacional de la Canción de Viña del Mar | 2026-02-23 | Rodrigo Villegas | Individual | Rodrigo Villegas | Karen Doggenweiler, Rafael Araneda | Gaviota de Oro x1, Gaviota de Plata x1 | true | 01:03:00 | Completo | https://youtu.be/oaft42hRaPQ |
| 4 | FVM2026 | Festival Internacional de la Canción de Viña del Mar | 2026-02-24 | Esteban Düch | Individual | Esteban Düch | Karen Doggenweiler, Rafael Araneda | Gaviota de Oro x1, Gaviota de Plata x1 | true | 01:15:00 | Completo | https://youtu.be/vO3UlzlyCL0 |
| 3 | FVM2026 | Festival Internacional de la Canción de Viña del Mar | 2026-02-25 | Asskha Sumathra | Individual | Asskha Sumathra | Karen Doggenweiler, Rafael Araneda | Gaviota de Oro x1, Gaviota de Plata x1 | false | 00:50:00 | Completo | https://youtu.be/VE3vKX_QcXU |
| 2 | FVM2026 | Festival Internacional de la Canción de Viña del Mar | 2026-02-26 | Piare con P | Individual | Piare con P | Karen Doggenweiler, Rafael Araneda | Gaviota de Oro x1, Gaviota de Plata x1 | true | 01:02:00 | Completo | https://youtu.be/-ed1PAJtFEk |
| 1 | FVM2026 | Festival Internacional de la Canción de Viña del Mar | 2026-02-27 | Pastor Rocha | Individual | Pastor Rocha | Karen Doggenweiler, Rafael Araneda | Gaviota de Oro x1, Gaviota de Plata x1 | true | 01:20:00 | Completo | https://youtu.be/QyRf6yAWYNk |

### Q3 — Premios por presentación

| id_edicion_festival | fecha_presentacion | nombre_elenco_humor | galardon | cantidad |
|---|---|---|---:|---:|
| FVM2025 | 2025-02-23 | George Harris | Sin premio | 0 |
| FVM2025 | 2025-02-24 | Chiqui Aguayo | Gaviota de Oro | 1 |
| FVM2025 | 2025-02-24 | Chiqui Aguayo | Gaviota de Plata | 1 |
| FVM2025 | 2025-02-26 | Edo Caroe | Gaviota de Oro | 1 |
| FVM2025 | 2025-02-26 | Edo Caroe | Gaviota de Plata | 1 |
| FVM2025 | 2025-02-27 | Juan Pablo López | Gaviota de Oro | 1 |
| FVM2025 | 2025-02-27 | Juan Pablo López | Gaviota de Plata | 1 |
| FVM2025 | 2025-02-28 | Pam Pam | Gaviota de Plata | 1 |
| FVM2025 | 2025-03-01 | Pedro Ruminot | Gaviota de Oro | 1 |
| FVM2025 | 2025-03-01 | Pedro Ruminot | Gaviota de Plata | 1 |
| FVM2026 | 2026-02-22 | Stefan Kramer | Gaviota de Oro | 1 |
| FVM2026 | 2026-02-22 | Stefan Kramer | Gaviota de Plata | 1 |
| FVM2026 | 2026-02-23 | Rodrigo Villegas | Gaviota de Oro | 1 |
| FVM2026 | 2026-02-23 | Rodrigo Villegas | Gaviota de Plata | 1 |
| FVM2026 | 2026-02-24 | Esteban Düch | Gaviota de Oro | 1 |
| FVM2026 | 2026-02-24 | Esteban Düch | Gaviota de Plata | 1 |
| FVM2026 | 2026-02-25 | Asskha Sumathra | Gaviota de Oro | 1 |
| FVM2026 | 2026-02-25 | Asskha Sumathra | Gaviota de Plata | 1 |
| FVM2026 | 2026-02-26 | Piare con P | Gaviota de Oro | 1 |
| FVM2026 | 2026-02-26 | Piare con P | Gaviota de Plata | 1 |
| FVM2026 | 2026-02-27 | Pastor Rocha | Gaviota de Oro | 1 |
| FVM2026 | 2026-02-27 | Pastor Rocha | Gaviota de Plata | 1 |

### Q4 — Totales de control

| presentaciones | premios | presentaciones_sin_premio | presentaciones_no_completadas | integrantes_humor | integrantes_animadores |
|---:|---:|---:|---:|---:|---:|
| 12 | 21 | 1 | 2 | 12 | 2 |

## Conclusión

Las 4 consultas se ejecutaron sin errores y los resultados coinciden con lo esperado: 12 presentaciones (6 por edición), 21 premios, una presentación sin premio (George Harris), dos presentaciones no completadas (Asskha Sumathra y George Harris), 12 integrantes de elencos de humor y 2 animadores.
