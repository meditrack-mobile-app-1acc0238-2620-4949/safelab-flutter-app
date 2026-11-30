# Verificación de User Flows

Los diagramas UF-01 a UF-07 del informe (rama `feature/av2-chapter-3`) se
contrastaron con el código de la app Android (`main`, etiqueta `av2-v2.5.3`).
Cuando difieren, manda el código. La comparación es una lectura del código; la
columna de estado indica qué se ha comprobado en la app Flutter.

## Estado por flujo

Solo UF-01 está conectado a la API. Las demás secciones avisan de que aún no
están disponibles.

| Flujo | Código Android frente al informe | Estado en Flutter |
|---|---|---|
| UF-01 Inicio de sesión | Admite correo **o usuario**; el informe menciona solo correo. Los errores de red se muestran traducidos; la captura muestra el error técnico. | Implementado. Probado en emulador de Android contra la API con dos roles (ver abajo); falta probarlo en un celular físico. El panel principal aún no muestra indicadores. |
| UF-02 Atender alerta | Las acciones dependen del permiso y del estado. Las capturas muestran un botón "Refresh data" que no existe. | Pendiente. |
| UF-03 Incidente | Investigar y resolver requieren `incidents.resolve`. Mismo botón en las capturas. | Pendiente. |
| UF-04 Límites de sensor | "Configure / reading" valida el rango; una lectura de texto debe borrarse o reemplazarse por un número. Los límites son por sensor, no por equipo (US25). Mismo botón en las capturas. | Pendiente. |
| UF-05 Monitoreo | No hay botón de actualización: se actualiza al navegar, al volver a la app y cada 15 s; ante un fallo permite reintentar desde el aviso. El texto y las capturas presentan "Refresh data". | Pendiente. |
| UF-06 Buscar equipo | Coincide la búsqueda y "No matching records". Mismo botón en las capturas. | Pendiente. |
| UF-07 Registrar equipo | El alta está en Más › Sedes y activos, no en Equipos. "Description or notes" se guarda como ubicación. El mensaje de validación permanece hasta el siguiente guardado. | Pendiente. |

## UF-01 paso a paso

| Paso del informe | En Flutter |
|---|---|
| Abrir la app, escribir correo y contraseña y pulsar "Sign in" | Igual; el campo admite correo o usuario. |
| Camino correcto: panel principal con indicadores del laboratorio | Llega al panel principal con el nombre de la empresa. **Sin indicadores todavía.** |
| Servidor no disponible: mensaje de conexión y reintento | Mensaje traducido; se conservan los campos y se puede reintentar. |
| Credenciales inválidas: mensaje junto al formulario y se conserva el correo | Igual; también se conserva la contraseña, como en Android. El mensaje se borra al escribir. |

El informe no describe estos casos, presentes en el código de Android y en
Flutter: cuenta pendiente de activación, fallo al cargar los datos después de
aceptar las credenciales (no se abre la sesión), campos vacíos (el servidor
responde HTTP 400) y administrador de plataforma, que no llega al panel de un
laboratorio. En Flutter ese administrador ve por ahora un aviso, con acceso a su
perfil y a cerrar sesión.

## Pruebas en emulador de Android

Realizadas el 2026-11-30 sobre la fase de sesión y navegación, con cuentas reales
de **coordinador bioclínico** y **técnico de laboratorio**. Funcionaron estos
casos:

1. Contraseña incorrecta: aparece el error, se conservan los campos y el mensaje
   se borra al escribir.
2. Modo avión: mensaje de conexión y reintento al recuperar la red.
3. Inicio de sesión correcto: panel principal con la empresa.
4. Retroceso desde el perfil y desde una sección de "Más" hasta Inicio y la
   salida de la app.
5. Cambio de tema e idioma con una pantalla abierta, que sigue abierta.
6. Cierre de sesión con el formulario vacío; al reabrir la app pide entrar y
   conserva tema e idioma.

Los demás roles, la cuenta pendiente de activación y el vencimiento de la sesión
no se han probado con la API; las pruebas automáticas los cubren con datos
simulados. Tampoco se ha probado en un celular físico.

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
| Contraseña en el inicio de sesión | siempre oculta | botón para mostrarla | evitar errores al escribir |
| Barra inferior sin permisos de vista | muestra solo "Más" | se oculta | la barra de Material requiere dos destinos |

## Pendiente

- Contraste y traducción de las etiquetas de estado y tarjetas de métricas.
- Conectar a la API el registro, la edición del perfil, la consola de plataforma
  y el contenido de cada sección.
- Volver a pedir los datos al navegar, al regresar a la app y cada 15 s. Hoy los
  datos del usuario se cargan solo al iniciar sesión, así que un cambio de
  permisos o una sesión vencida aún no se detectan durante el uso.
- Probar con cuentas reales los demás roles.
- Probar los flujos en un dispositivo físico.
