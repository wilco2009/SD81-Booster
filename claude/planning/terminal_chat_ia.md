# Terminal de chat de IA en el SD81 Booster

Estado: idea discutida (2026-12-12), **sin código**.

## Decisiones del usuario
- Opción **B**: autónomo en el ESP32, sin ningún intermediario (descartada la pasarela en PC).
- Interesa que sea gratuito.

## Diseño propuesto (pendiente de aprobar)
1. Comando `AT+AI` en el ESP32 que entra en modo chat. TELNET.BIN sin cambios, nada de Z80.
2. El ESP32 hace eco y borrado, envía con ENTER, llama por HTTPS, recibe en streaming,
   convierte UTF-8 a CP437, quita Markdown y corta a 80 columnas.
3. API compatible con OpenAI: dirección, clave y modelo configurables. Cada usuario pone su clave.
4. Clave en la memoria del módulo, no en la SD (el servidor web de archivos la expondría).
5. Historial corto (RAM del módulo y límite de tokens).

## Riesgos
- RAM: TLS junto con web, BLE y MQTT. Probarlo lo primero en placa.
- El emulador no soporta TLS (`net/net_shim.cpp`): probar el formato contra un servidor HTTP local falso.

## Proveedores (consultado 2026-12-12; cambian a menudo, revisar antes de implementar)
- Groq: https://console.groq.com/docs/rate-limits (30 pet/min, 1.000/día, 8K tokens/min, 200K/día;
  sin confirmar que sea el plan gratis ni que no pida tarjeta). Candidato para empezar.
- Gemini: https://aistudio.google.com/docs/terms (en el EEE exige versión de pago si se ofrece la app a usuarios).
- Suscripciones de chat: Anthropic no las permite en terceros. OpenAI tiene "Sign in with ChatGPT"
  (https://developers.openai.com/siwc/token-sharing-open-source), pero exige navegador con callback
  en 127.0.0.1; el ESP32 no puede solo.

## Pendiente
- Que el usuario saque una clave gratuita y compruebe si pide tarjeta.
