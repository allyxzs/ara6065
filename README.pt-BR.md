# Curador de Águas e Enchentes Urbanas · ARA 6065

![demo](assets/demo.gif)

[English](README.md) · [Português](README.pt-BR.md) · [Español](README.es.md)

[![CI](https://github.com/allyxzs/ara6065/actions/workflows/ci.yml/badge.svg)](https://github.com/allyxzs/ara6065/actions/workflows/ci.yml)

<img src="assets/logo.svg" width="84" align="right" alt="Curador de Águas e Enchentes Urbanas logo">

**Organizador de kit de emergência doméstica.** Crystal, local-first, trilingual (EN/PT/ES).

## O que faz

Organizador de kit de emergência doméstica. A demo é offline e determinística: mesma entrada, mesma saída, sempre.

- Água, lanterna, documentos em capa impermeável, remédios e carregadores: confira validades num dia calmo, não durante a tempestade.
- O kit sustenta a casa por horas, não substitui orientação oficial: em emergência, ligue para os serviços de emergência e siga a Defesa Civil.
- Progresso é informação, não pressão: uma semana de cidade mais lenta é dado para o plano, e a vida real dita o ritmo antes de qualquer prazo.
- Tudo fica neste aparelho: exporte um backup JSON local sob seu controle; nada sobre seus vizinhos, sua casa ou você é enviado a lugar nenhum.

![Print da tela](assets/print.png)

## Como rodar

Você precisa de [Crystal](https://crystal-lang.org/install/) 1.10+ (sem shards, só stdlib).

```sh
make demo     # deterministic demo
make serve    # web UI + API
make check    # format, specs, demo, chart diff, build
```

Depois abra <http://127.0.0.1:60650> — EN por padrão, PT/ES no seletor (preferência salva).

## Exemplo real (demo determinística)

Entradas (veja `exemplo/entrada.json`):

- **Itens do kit de emergência a organizar** = `42.0`
- **Itens já guardados e conferidos** = `15.0`
- **Itens conferidos por semana** = `3.0`
- **Semanas de revisão do kit** = `9.0`

Saídas:

- **Itens que faltam organizar**: `27.0`
- **Necessário por semana**: `3.0`
- **Projeção de itens prontos**: `42.0`
- **Prontidão do kit (%)**: `35.71`

```console
$ ./bin/ara6065 demo
Urban Water & Floods Curator
{"agent": "ara6065", "name": "Urban Water & Floods Curator", "inputs": [42.0, 15.0, 3.0, 9.0], "result": [27.0, 3.0, 42.0, 35.71]}
$ ./bin/ara6065 calculate 42.0 15.0 3.0 9.0 1
```

![Número principal por ritmo](assets/grafico.svg)

## API

| Route | Description |
|---|---|
| `GET /` | Trilingual web UI |
| `GET /api/health` | `{"ok":true,"agent":"ara6065","port":60650}` |
| `GET /api/demo` | Deterministic demo as JSON |
| `POST /api/calculate` | `{"a":..,"b":..,"c":..,"d":..,"variant":1}` → result JSON |

## Arquitetura

Programa Crystal único: núcleo de cálculo puro, CLI e `HTTP::Server` da stdlib ligado só em `127.0.0.1`. A página trilíngue (EN padrão, PT, ES, preferência salva em `localStorage`) vai embutida no binário; a mesma fórmula roda no navegador, na CLI e em `POST /api/calculate`, e os specs prendem os três aos mesmos números.

## Privacidade

Local e privado: sem conta, sem nuvem, sem telemetria, sem requisições externas. Seus vizinhos, sua casa e suas notas nunca saem desta máquina; exportar e importar são arquivos JSON locais sob seu controle.

## Limites honestos

Ferramenta educativa e local: sem contas, sem rastreamento, nada sai deste aparelho e nenhum dado de vizinhos ou da sua casa é enviado a lugar nenhum. Não substitui profissional habilitado nem serviços de emergência e não dá recomendação personalizada de saúde ou segurança. Saúde e emergência são só educativos: em emergência, ligue para os serviços de emergência. Não substitui a Defesa Civil nem os serviços de emergência: em enchente, siga as orientações oficiais e nunca atravesse ruas alagadas. O kit sustenta a casa por horas, não substitui orientação oficial: em emergência, ligue para os serviços de emergência e siga a Defesa Civil.

## Testes

`make check` roda `crystal tool format --check`, `crystal spec` (matemática do núcleo com caso conferido à mão, fator de ritmo, validação, limites educativos nos três idiomas, export/import local, página trilíngue, exemplo de acessibilidade - link de pular, foco visível, aria-live, movimento reduzido, texto alternativo - READMEs linkados, gráfico determinístico), a demo, um diff do gráfico e um build limpo.

## Licença

MIT © 2026 allyxzs. Parte da família ARA (60xx · Bairro, Cidade & Vida Urbana).
