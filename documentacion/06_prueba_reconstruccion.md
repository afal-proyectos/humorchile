# 06 — Prueba de reconstrucción desde cero (HU0.10)

> Objetivo: comprobar que la base del Sprint 0 se puede reconstruir únicamente con los archivos del repositorio y el procedimiento del `README.md`, sin pasos manuales no documentados.
> Fecha de preparación: 29-12-2026.
> Fecha de ejecución: 29-12-2026.
> Estado: **completada con éxito**.

## 1. Preparación

- Procedimiento seguido: `README.md`, secciones 4 y 5.
- Como el plan Free de Supabase no permite un segundo proyecto en este caso, la prueba se hizo en un **PostgreSQL estándar limpio local**, administrado con **pgAdmin 4** (ver `README.md`, secciones 5.1 y 5.2). El esquema del Sprint 0 no usa funciones exclusivas de Supabase.
- No se modificó la base principal de Supabase durante esta prueba.
- No se modificaron archivos SQL durante la prueba.
- Entorno elegido: **PostgreSQL local con pgAdmin 4**, base `humor_chile_prueba` (DS-18).
- Versión de PostgreSQL local: **18.4**.
- La alternativa Neon (PostgreSQL en la nube) queda documentada en el README para pruebas futuras.

## 2. Lista de verificación de la ejecución

- [ok ] PostgreSQL limpio disponible: base local `humor_chile_prueba` en PostgreSQL 18.4, administrada con pgAdmin 4.
- [ok ] `.env` local configurado según el README y `.env` ignorado por Git.
- [ok ] `001_esquema_minimo.sql` ejecutado sin errores.
- [ok ] `002_ajuste_enum_genero.sql` ejecutado sin errores.
- [ok ] `003_seed_catalogos_base.sql` ejecutado sin errores.
- [ok ] `004_seed_personas_elencos.sql` ejecutado sin errores.
- [ok ] `005_seed_presentaciones.sql` ejecutado sin errores.
- [ok ] `Q1` de `consultas_verificacion.sql` ejecutada: 2 filas; `FVM2026` = 6 y `FVM2025` = 6.
- [ok ] `Q2` ejecutada: 12 filas; una por presentación; George Harris con `Sin premios` y Pam Pam solo con `Gaviota de Plata`.
- [ok ] `Q3` ejecutada: 22 filas (21 con premio + 1 sin premio).
- [ok ] `Q4` ejecutada: `12 | 21 | 1 | 2 | 12 | 2`.
- [ok ] No aparecieron pasos manuales no documentados en el README.

## 3. Resultados registrados

| Consulta | Resultado obtenido | ¿Coincide con lo esperado? |
|---|---|---|
| Q1 | 2 filas: `FVM2026` = 6 presentaciones y `FVM2025` = 6 presentaciones. | Sí |
| Q2 | 12 filas (una por presentación); Pam Pam solo con Gaviota de Plata y George Harris sin premios. | Sí |
| Q3 | 22 filas (21 con premio + 1 sin premio). | Sí |
| Q4 | `12 | 21 | 1 | 2 | 12 | 2`. | Sí |

### Observaciones

- La reconstrucción se ejecutó sin errores en PostgreSQL 18.4 desde una base local vacía.
- Los resultados coinciden con los obtenidos sobre la base principal en Supabase (`documentacion/03_verificacion_sprint0.md`), lo que confirma que los scripts son reproducibles en PostgreSQL estándar.
- La diferencia de versión mayor (PostgreSQL 18.4 local frente a la versión del proyecto Supabase) no afectó la ejecución: el esquema del Sprint 0 usa características estándar de PostgreSQL.

## 4. Conclusión

La base del Sprint 0 se reconstruye desde cero siguiendo únicamente el `README.md` y los archivos de `app/esquema_db/`. Las cuatro consultas de verificación devuelven los mismos resultados esperados y la prueba no requirió pasos manuales no documentados. **HU0.10 queda cerrada.**
