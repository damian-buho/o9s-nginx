<!--
SPDX-FileCopyrightText: 2026 Damián Búho <damian.buho@proton.me>

SPDX-License-Identifier: MIT
-->

<!-- textlint-disable terminology,common-misspellings -->

# Recarga en vivo de la configuración

- Las ediciones de las plantillas del árbol de configuración vuelven a renderizar y recargan nginx sin reiniciar el proceso y sin cortar las conexiones abiertas.
- Una vigilancia del sistema de archivos reacciona a las plantillas guardadas; una señal de recarga renderiza primero y recarga después.
- Una comprobación de configuración fallida mantiene sirviendo la configuración anterior; la vigilancia se rearma sola tras un desbordamiento.
- Desactivada por defecto; un solo interruptor la activa.

<!-- textlint-enable -->