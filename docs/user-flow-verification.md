# Verificación de User Flows

Los diagramas UF-01 a UF-07 del informe (rama `feature/av2-chapter-3`) se
contrastaron con el código de la app Android (`main`, etiqueta `av2-v2.5.3`).
Cuando difieren, manda el código. La comparación es una lectura del código: aún
no se ha ejecutado ningún flujo en un dispositivo.

## Estado por flujo

La app Flutter todavía usa datos de demostración. Ningún flujo está conectado a
la API.

| Flujo | Código Android frente al informe | Estado en Flutter |
|---|---|---|
| UF-01 Inicio de sesión | Admite correo **o usuario**; el informe menciona solo correo. Los errores de red se muestran traducidos; la captura muestra el error técnico. | Pendiente. Listos los mensajes de red en ambos idiomas. |
| UF-02 Atender alerta | Las acciones dependen del permiso y del estado. Las capturas muestran un botón "Refresh data" que no existe. | Pendiente. |
| UF-03 Incidente | Investigar y resolver requieren `incidents.resolve`. Mismo botón en las capturas. | Pendiente. |
| UF-04 Límites de sensor | "Configure / reading" valida el rango; una lectura de texto debe borrarse o reemplazarse por un número. Los límites son por sensor, no por equipo (US25). Mismo botón en las capturas. | Pendiente. |
| UF-05 Monitoreo | No hay botón de actualización: se actualiza al navegar, al volver a la app y cada 15 s; ante un fallo permite reintentar desde el aviso. El texto y las capturas presentan "Refresh data". | Pendiente. |
| UF-06 Buscar equipo | Coincide la búsqueda y "No matching records". Mismo botón en las capturas. | Pendiente. |
| UF-07 Registrar equipo | El alta está en Más › Sedes y activos, no en Equipos. "Description or notes" se guarda como ubicación. El mensaje de validación permanece hasta el siguiente guardado. | Pendiente. |

## Diferencias intencionales con Android

| Tema | Android | Flutter | Motivo |
|---|---|---|---|
| Tema e idioma al reiniciar | vuelven a claro e inglés | se conservan; claro e inglés la primera vez | preferencia local |
| Mensajes de red en español | "Comprueba" | "Verifica" | español latinoamericano |
| Idioma de las peticiones | no envía `Accept-Language` | envía `en-US` o `es-419` | mensajes del servidor en el idioma de la app |
| Texto secundario, tema claro | `#64748B` | `#607086` | contraste mínimo 4.5:1 |
| Texto de error, tema claro | `#EF4444` | `#B91C1C` | contraste mínimo 4.5:1 |
| Texto de error, tema oscuro | `#EF4444` | `#F87171` | contraste mínimo 4.5:1 |
| Texto e iconos de marca, tema oscuro | `#4F35E8` | `#B4A9FF` | contraste |
| Copias de seguridad del sistema | permitidas | desactivadas | evitar copias de datos locales |

## Pendiente

- Contraste y traducción de las etiquetas de estado y tarjetas de métricas.
- Probar los flujos en un dispositivo físico.
