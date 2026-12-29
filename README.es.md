# Curador de Aguas e Inundaciones Urbanas · ARA 6065

![demo](assets/demo.gif)

[English](README.md) · [Português](README.pt-BR.md) · [Español](README.es.md)

[![CI](https://github.com/allyxzs/ara6065/actions/workflows/ci.yml/badge.svg)](https://github.com/allyxzs/ara6065/actions/workflows/ci.yml)

<img src="assets/logo.svg" width="84" align="right" alt="Curador de Aguas e Inundaciones Urbanas logo">

**Organizador del kit de emergencia doméstica.** Crystal, local-first, trilingual (EN/PT/ES).

## Qué hace

Organizador del kit de emergencia doméstica. La demo es offline y determinística: misma entrada, misma salida, siempre.

- Agua, linterna, documentos en funda impermeable, medicamentos y cargadores: revisa vencimientos en un día calmo, no durante la tormenta.
- El kit sostiene la casa por horas, no reemplaza la orientación oficial: en una emergencia, llama a los servicios de emergencia y sigue a la Defensa Civil.
- El progreso es información, no presión: una semana de ciudad más lenta es un dato para el plan, y la vida real marca el ritmo antes que cualquier plazo.
- Todo queda en este dispositivo: exporta una copia JSON local bajo tu control; nada sobre tus vecinos, tu casa o ti se envía a ningún lugar.

![Captura de pantalla](assets/print.png)

## Cómo ejecutarlo

Necesitas [Crystal](https://crystal-lang.org/install/) 1.10+ (sin shards, solo stdlib).

```sh
make demo     # deterministic demo
make serve    # web UI + API
make check    # format, specs, demo, chart diff, build
```

Luego abre <http://127.0.0.1:60650> — EN por defecto, PT/ES en el selector (preferencia guardada).

## Ejemplo real (demo determinística)

Entradas (ver `exemplo/entrada.json`):

- **Artículos del kit de emergencia por organizar** = `42.0`
- **Artículos ya guardados y revisados** = `15.0`
- **Artículos revisados por semana** = `3.0`
- **Semanas de revisión del kit** = `9.0`

Salidas:

- **Artículos que faltan organizar**: `27.0`
- **Necesario por semana**: `3.0`
- **Proyección de artículos listos**: `42.0`
- **Preparación del kit (%)**: `35.71`

```console
$ ./bin/ara6065 demo
Urban Water & Floods Curator
{"agent": "ara6065", "name": "Urban Water & Floods Curator", "inputs": [42.0, 15.0, 3.0, 9.0], "result": [27.0, 3.0, 42.0, 35.71]}
$ ./bin/ara6065 calculate 42.0 15.0 3.0 9.0 1
```

![Cifra principal por ritmo](assets/grafico.svg)

## API

| Route | Description |
|---|---|
| `GET /` | Trilingual web UI |
| `GET /api/health` | `{"ok":true,"agent":"ara6065","port":60650}` |
| `GET /api/demo` | Deterministic demo as JSON |
| `POST /api/calculate` | `{"a":..,"b":..,"c":..,"d":..,"variant":1}` → result JSON |

## Arquitectura

Programa Crystal único: núcleo de cálculo puro, CLI y `HTTP::Server` de la stdlib ligado solo a `127.0.0.1`. La página trilingüe (EN por defecto, PT, ES, preferencia guardada en `localStorage`) va incrustada en el binario; la misma fórmula corre en el navegador, la CLI y `POST /api/calculate`, y los specs fijan los tres a los mismos números.

## Privacidad

Local y privado: sin cuenta, sin nube, sin telemetría, sin peticiones externas. Tus vecinos, tu casa y tus notas nunca salen de esta máquina; exportar e importar son archivos JSON locales bajo tu control.

## Límites honestos

Herramienta educativa y local: sin cuentas, sin rastreo, nada sale de este dispositivo y ningún dato de vecinos o de tu casa se envía a ningún lugar. No reemplaza a un profesional calificado ni a los servicios de emergencia y no da recomendación personalizada de salud o seguridad. Salud y emergencia son solo educativos: en una emergencia, llama a los servicios de emergencia. No reemplaza a la Defensa Civil ni a los servicios de emergencia: en una inundación, sigue las orientaciones oficiales y nunca cruces calles inundadas. El kit sostiene la casa por horas, no reemplaza la orientación oficial: en una emergencia, llama a los servicios de emergencia y sigue a la Defensa Civil.

## Pruebas

`make check` ejecuta `crystal tool format --check`, `crystal spec` (matemática del núcleo con caso verificado a mano, factor de ritmo, validación, límites educativos en los tres idiomas, export/import local, página trilingüe, ejemplo de accesibilidad - enlace de salto, foco visible, aria-live, movimiento reducido, texto alternativo - READMEs enlazados, gráfico determinístico), la demo, un diff del gráfico y una compilación limpia.

## Licencia

MIT © 2026 allyxzs. Parte de la familia ARA (60xx · Barrio, Ciudad y Vida Urbana).
