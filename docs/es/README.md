<!--
SPDX-FileCopyrightText: 2026 Damián Búho <damian.buho@proton.me>
SPDX-License-Identifier: MIT
pf-cli-managed: yes
-->

<!-- textlint-disable terminology,common-misspellings -->

[English](../../README.md) · [Українська](../uk/README.md)

# O9S / Nginx

Nginx compilado desde fuente con HTTP/3, brotli y zstd — cada directiva por variable de entorno, con módulos opcionales ACME, OpenTelemetry y cabeceras de seguridad.

[![Stand with Ukraine](https://raw.githubusercontent.com/vshymanskyy/StandWithUkraine/main/badges/StandWithUkraine.svg)](https://damian-buho.github.io/support-ukraine/) [![Projectfile inside](https://badges.kiota.ch/static/v1?label=projectfile&message=inside&labelColor=0d0d0d&color=8c6723&style=flat-square)](https://projectfile.org) [![License](https://badges.kiota.ch/static/v1?label=license&message=MIT&color=1e5913&style=flat-square)](../../LICENSE) [![Cosign](https://badges.kiota.ch/static/v1?label=cosign&message=enabled&color=1e5913&style=flat-square)](https://docs.sigstore.dev/cosign/verifying/verify/) ![ClamAV scanned](https://badges.kiota.ch/static/v1?label=clamav&message=scanned&color=1877aa&style=flat-square) [![PRs welcome](https://badges.kiota.ch/static/v1?label=PRs&message=welcome&color=1e5913&style=flat-square)](CONTRIBUTING.md) [![REUSE compliance](https://api.reuse.software/badge/github.com/damian-buho/o9s-nginx)](https://api.reuse.software/info/github.com/damian-buho/o9s-nginx)

![Project status](https://badges.kiota.ch/static/v1?label=status&message=maintained&color=1d63ed&style=flat-square) [![Last commit on GitHub](https://badges.kiota.ch/github/last-commit/damian-buho/o9s-nginx?label=last%20commit%20on%20GitHub&style=flat-square)](https://github.com/damian-buho/o9s-nginx) [![Last commit on kiota.ch](https://badges.kiota.ch/gitea/last-commit/o9s/nginx?gitea_url=https://kiota.ch&label=last%20commit%20on%20kiota.ch&style=flat-square)](https://kiota.ch/o9s/nginx)

[![Publish pipeline on GitHub](https://github.com/damian-buho/o9s-nginx/actions/workflows/published.yaml/badge.svg?style=flat-square)](https://github.com/damian-buho/o9s-nginx/actions) [![Vulnerability audit on GitHub](https://github.com/damian-buho/o9s-nginx/actions/workflows/audited.yaml/badge.svg?style=flat-square)](https://github.com/damian-buho/o9s-nginx/actions) [![Dependency freshness on GitHub](https://github.com/damian-buho/o9s-nginx/actions/workflows/check-outdated.yaml/badge.svg?style=flat-square)](https://github.com/damian-buho/o9s-nginx/actions) [![Analysis sweep on GitHub](https://github.com/damian-buho/o9s-nginx/actions/workflows/analyzed.yaml/badge.svg?style=flat-square)](https://github.com/damian-buho/o9s-nginx/actions)

[![Publish pipeline on kiota.ch](https://kiota.ch/o9s/nginx/badges/workflows/published.yaml/badge.svg?style=flat-square)](https://kiota.ch/o9s/nginx/actions) [![Vulnerability audit on kiota.ch](https://kiota.ch/o9s/nginx/badges/workflows/audited.yaml/badge.svg?style=flat-square)](https://kiota.ch/o9s/nginx/actions) [![Dependency freshness on kiota.ch](https://kiota.ch/o9s/nginx/badges/workflows/check-outdated.yaml/badge.svg?style=flat-square)](https://kiota.ch/o9s/nginx/actions) [![Analysis sweep on kiota.ch](https://kiota.ch/o9s/nginx/badges/workflows/analyzed.yaml/badge.svg?style=flat-square)](https://kiota.ch/o9s/nginx/actions)

## Proyecto original

Este proyecto empaqueta [nginx](https://nginx.org) (`BSD-2-Clause`).
Gracias a: Igor Sysoev and Nginx, Inc.

## Características

- Automatización integrada de certificados ACME
- IP real del cliente detrás de CDN
- Compresión Brotli, zstd y gzip
- Configuración solo mediante variables de entorno
- robots.txt con Content Signals para IA
- Base para imágenes basadas en nginx
- Páginas de error localizadas y autosuficientes
- HTTP/3 (QUIC)
- Recarga en vivo de la configuración
- Tipos de contenido y caché correctos
- Trazas OpenTelemetry y registros de acceso en JSON
- Indicaciones de recursos automáticas
- Redirecciones para páginas movidas
- Cabeceras de seguridad
- Validación de la configuración y healthchecks propios de nginx
- Modos de servicio listos para usar
- Precompresión de recursos estáticos
- Valores TLS reforzados por defecto

También hereda las características de B19 / Ubuntu; consulta [Características](FEATURES.md) para ver la lista completa.

## Inicio rápido

Guarda esto como `compose.yaml`:

```yaml
---
services:
  nginx:
    image: docker.io/damianbuho/o9s-nginx:latest
    ports:
      - "8080:8080"
    cap_drop: [ALL]
    security_opt: [no-new-privileges:true]
    restart: unless-stopped
```

Después, arráncalo con `docker compose up --detach`.

## Qué entrega este proyecto

- **Imagen de contenedor** `ghcr.io/damian-buho/o9s/nginx:latest`
- **Imagen de contenedor** `damianbuho/o9s-nginx:latest`
- **Servicio** `nginx` — escucha en `8080 (http)` — Servidor web nginx

## Instalación

Descarga la imagen de contenedor publicada:

### Descargar de GHCR — linux/amd64, linux/arm64

```sh
docker pull ghcr.io/damian-buho/o9s/nginx:latest
```

### Descargar de DockerHub — linux/amd64

```sh
docker pull damianbuho/o9s-nginx:latest
```

Las versiones estables también publican las etiquetas `X.Y.Z`, `X.Y` y `X`: descarga el nivel de precisión que quieras fijar.

Si los registros anteriores no están disponibles, descarga desde el origen:

### Descargar de Kiota — linux/amd64

```sh
docker pull kiota.ch/o9s/nginx:latest
```

## Uso

Ejecuta el servicio en segundo plano, publicando sus puertos:

### Desde GHCR

```sh
docker run --detach --publish 8080:8080/tcp ghcr.io/damian-buho/o9s/nginx:latest
```

### Desde DockerHub

```sh
docker run --detach --publish 8080:8080/tcp damianbuho/o9s-nginx:latest
```

Después, comprueba que responde:

```sh
curl http://localhost:8080/
```

## Compilación

Clona el repositorio con sus submódulos:

```sh
git clone --recurse-submodules https://github.com/damian-buho/o9s-nginx nginx && cd nginx
```

Construye la imagen de contenedor en local:

```sh
make container-build
```

- [Referencia del Makefile](../how-to/MAKEFILE.md)

Ejecuta `make` sin argumentos para el destino predeterminado; ejecuta `make help` para listar todos los destinos.

Para el bucle de desarrollo local, `make dev-container` levanta el dev-container.

Puntos de entrada de la canalización:

- `make analyzed` — Ejecuta el análisis pesado (pruebas de mutación, benchmarks)
- `make audited` — Vuelve a escanear las dependencias fijadas y los artefactos publicados en busca de vulnerabilidades nuevas
- `make check-outdated` — Informa de cada dependencia fijada que va por detrás de su versión upstream
- `make release-is-ready` — Ejecuta localmente el pipeline pseudo-CI — compila, prueba y escanea, sin publicar

## Hoja de ruta

Consulta la [Hoja de ruta](../ROADMAP.md) para ver lo que viene.

## Políticas

- [Cómo contribuir](CONTRIBUTING.md)
- [Política de seguridad](SECURITY.md)
- [Cómo obtener ayuda](SUPPORT.md)
- [Código de conducta](CODE_OF_CONDUCT.md)
- [Política sobre IA y LLM](AI_POLICY.md)

## Enlaces

- [Incidencias en GitHub](https://github.com/damian-buho/o9s-nginx/issues)
- [Especificación de Projectfile](https://projectfile.org)

## Licencia

El empaquetado de este repositorio se publica bajo la licencia MIT — consulta el archivo [LICENSE](../../LICENSE) para más detalles.

<!-- textlint-enable -->
