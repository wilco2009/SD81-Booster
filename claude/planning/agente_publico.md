# Agente de Claude público para crear software de SD81 Booster

Estado (2026-12-12): **preparación, sin publicar**.

## Decisiones del usuario
- Camino A: plugin de Claude Code (cada usuario usa su propia cuenta); descartado, de momento, el servicio alojado.
- No publicar nada hasta que todo esté claro.
- La versión Linux del emulador tiene que funcionar igual de bien que la de Windows (lo lleva la sesión del emulador).

## Trabajo previo a publicar
1. Publicar el driver de pruebas (`tools/sd81drv.py`, `sd81drv.md`, `src/test_driver.cpp`) en una versión del emulador.
2. Referencia del hardware como skill, partiendo de los manuales.
3. Generalizar `sd81-dev`: quitar rutas y reglas personales, ruta del emulador configurable.
4. Proyecto de ejemplo con prueba automática.
5. Empaquetar como plugin y probar en un PC limpio.

## Por aclarar
- Lenguajes que debe cubrir (ASM, BASIC, C con z88dk, Boriel).
- Idioma del agente y la documentación.
- Dónde vive el repositorio.
