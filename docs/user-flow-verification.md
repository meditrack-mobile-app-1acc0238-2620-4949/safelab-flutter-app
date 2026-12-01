# Verificación de User Flows

Los diagramas UF-01 a UF-07 del informe (rama `feature/av2-chapter-3`) se
contrastaron con el código de la app Android (`main`, etiqueta `av2-v2.5.3`).
Cuando difieren, manda el código. La comparación es una lectura del código; la
columna de estado indica qué se ha comprobado en la app Flutter.

## Estado por flujo

Los siete flujos están conectados a la API. Lo probado en emulador se detalla más
abajo; el resto, incluidas todas las operaciones que modifican datos, solo lo
cubren las pruebas automáticas con datos simulados.

| Flujo | Código Android frente al informe | Estado en Flutter |
|---|---|---|
| UF-01 Inicio de sesión | Admite correo **o usuario**; el informe menciona solo correo. Los errores de red se muestran traducidos; la captura muestra el error técnico. | Implementado. Probado en emulador de Android contra la API con dos roles (ver abajo); falta probarlo en un celular físico. |
| UF-02 Atender alerta | Las acciones dependen del permiso y del estado. Las capturas muestran un botón "Refresh data" que no existe. | Implementado. Sin probar contra la API. |
| UF-03 Incidente | Investigar y resolver requieren `incidents.resolve`. Mismo botón en las capturas. | Implementado. Sin probar contra la API. |
| UF-04 Límites de sensor | "Configure / reading" valida el rango; una lectura de texto debe borrarse o reemplazarse por un número. Los límites son por sensor, no por equipo (US25). Mismo botón en las capturas. | Implementado. Sin probar contra la API. |
| UF-05 Monitoreo | No hay botón de actualización: se actualiza al navegar, al volver a la app y cada 15 s; ante un fallo permite reintentar desde el aviso. El texto y las capturas presentan "Refresh data". | Implementado. En emulador, conteos, lista y detalle coincidieron con Android y la app se actualizó al volver a ella; el resto falta probarlo contra la API. |
| UF-06 Buscar equipo | Coincide la búsqueda y "No matching records". Las capturas muestran además "Refresh data", que no existe, y "Export CSV", "Actions" y "Record maintenance"; las dos últimas modifican datos. | Búsqueda, detalle y exportación a CSV implementados. En emulador, el total de resultados coincidió con Android; la exportación se detalla abajo y el resto falta probarlo contra la API. Acciones sobre equipos y registro de mantenimiento implementados, sin probar contra la API. |
| UF-07 Registrar equipo | El alta está en Más › Sedes y activos, no en Equipos. "Description or notes" se guarda como ubicación. El mensaje de validación permanece hasta el siguiente guardado. | Implementado. Sin probar contra la API. |

## UF-01 paso a paso

| Paso del informe | En Flutter |
|---|---|
| Abrir la app, escribir correo y contraseña y pulsar "Sign in" | Igual; el campo admite correo o usuario. |
| Camino correcto: panel principal con indicadores del laboratorio | Panel principal con el nombre de la empresa, los cinco indicadores, accesos rápidos y las últimas alertas. |
| Servidor no disponible: mensaje de conexión y reintento | Mensaje traducido; se conservan los campos y se puede reintentar. |
| Credenciales inválidas: mensaje junto al formulario y se conserva el correo | Igual; también se conserva la contraseña, como en Android. El mensaje se borra al escribir. |

El informe no describe estos casos, presentes en el código de Android y en
Flutter: cuenta pendiente de activación, fallo al cargar los datos después de
aceptar las credenciales (no se abre la sesión), campos vacíos (el servidor
responde HTTP 400) y administrador de plataforma, que no llega al panel de un
laboratorio, sino al resumen de su consola.

## UF-02 paso a paso

| Paso del informe | En Flutter |
|---|---|
| Abrir "Alerts" y filtrar las activas | Lista de alertas con filtro de estado "Active". |
| Abrir el detalle | Diálogo con sus campos. |
| Desplegar "Actions" | "Acknowledge", "Resolve alert" y "Escalate", según permisos y estado. |
| Camino correcto: reconocer la alerta | Se envía una vez, se piden los datos de nuevo y la lista muestra "Acknowledged". |
| Técnico sin permiso para reconocer: solo escalar | El menú ofrece únicamente "Escalate". La API crea un incidente y la alerta pasa a "Escalated". |

Como en Android, quien puede reconocer tiene además el atajo "Acknowledge alerts"
bajo las listas de Alertas.

## UF-03 paso a paso

| Paso del informe | En Flutter |
|---|---|
| Abrir "Incidents" y el detalle de un incidente | Botón "Incidents" de la pestaña Alerts y diálogo de detalle. |
| Elegir "Investigate" en "Actions" | Se envía una vez, se piden los datos de nuevo y se muestra "Investigating". |
| Técnico: solo consulta | Sin menú de acciones; la fila solo abre el detalle. |

"Close incident" aparece cuando el incidente está resuelto; la API rechaza cerrar
uno sin resolver.

## UF-04 paso a paso

Ningún rol trae `sensors.configure`: el gerente debe concederlo a la cuenta.

| Paso del informe | En Flutter |
|---|---|
| Abrir "Sensors" con permiso de configuración | La lista ofrece "Actions". |
| Elegir "Configure / reading" | Diálogo "Edit record" con nombre, código, unidad, mínimo, máximo y lectura. |
| Mínimo menor que máximo: guardar | Guarda la configuración y, si cambió, la lectura; el diálogo se cierra y se piden los datos de nuevo. |
| Rango inválido: corregir y reintentar | "Invalid name or threshold range"; no se envía nada. |
| Usuario sin permiso | La lista no ofrece "Actions". |

## UF-05 paso a paso

| Paso del informe | En Flutter |
|---|---|
| Abrir "Sensors" | Lista de sensores con código, lectura y estado. |
| Pulsar "Refresh data" | No existe el botón, como en el código de Android: se actualiza al navegar, al volver a la app y cada 15 s. |
| Abrir el detalle de un sensor | Diálogo con sus campos, que se actualiza mientras está abierto. |
| Sensor conectado y en rango: "Normal" | Etiqueta "Normal". |
| Error de red: se conservan los datos y se puede reintentar | Aviso "Sync failed — retry" con el motivo. El informe muestra el error técnico. |
| Sensor desconectado o fuera de rango | Etiquetas "Disconnected" y "Out-of-range", en gris como en Android. La atención de alertas es UF-02. |

## UF-06 paso a paso

| Paso del informe | En Flutter |
|---|---|
| Abrir la lista de equipos | Pestaña "Equipment" (con permiso de mantenimiento) o Más › Sedes y activos › Activos. |
| Escribir un término en el buscador | Filtra al escribir, sin distinguir mayúsculas, en todos los campos del registro y sus nombres, como en Android. |
| Con coincidencias: lista filtrada y detalle | Igual, con el número de registros. |
| Sin coincidencias: mensaje y cambiar el término | "No matching records"; al cambiar el término vuelve la lista. |
| "Export CSV", visible en las capturas | Copia al portapapeles los registros que se muestran y lo indica. |

## UF-07 paso a paso

| Paso del informe | En Flutter |
|---|---|
| Abrir Más › Sedes y activos y elegir "Assets" | Lista de activos y botón "Add equipment" con permiso `assets.manage`. |
| Abrir el formulario | "Name or title", "Description or notes" y, para el gerente, el empleado responsable. |
| Completar y guardar | Se envía una vez, se piden los datos de nuevo y aparece "Record saved". |
| Campos obligatorios vacíos: corregir y guardar | "Enter a name and select an assigned facility."; no se envía nada. |
| Técnico | No hay botón para agregar. |

## Pruebas en emulador de Android

### Sesión y navegación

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

### Lectura de datos

Realizadas el 2026-11-30 con una cuenta real de **técnico de laboratorio**,
comparando con la app Android:

- UF-05: los conteos, la lista y el detalle coincidieron.
- UF-06: el total de resultados de la búsqueda coincidió.

### Exportación a CSV y actualización

Realizadas el 2026-11-30 con una cuenta real de **técnico de laboratorio**:

- Export CSV: el encabezado y las filas coincidieron con los del CSV de la app
  Android.
- La app actualizó los datos al volver a ella.

### Sin probar contra la API

La actualización al navegar y cada 15 s, el fallo de red con reintento, la
búsqueda sin coincidencias, el filtro de estado, el vencimiento de la sesión, los
cambios de permisos y la cuenta pendiente de activación solo los cubren las pruebas
automáticas, con datos simulados. Lo mismo ocurre con la exportación junto a la
búsqueda y al filtro y con el apóstrofo ante posibles fórmulas. **El CSV no se ha
pegado en ninguna hoja de cálculo.** La lectura de datos y la exportación no se han
probado con otros roles. Tampoco se ha probado en un celular físico.

Ninguna acción, alta, edición ni borrado se ha enviado a la API desde la app
Flutter, tampoco el registro, el perfil, las invitaciones, los permisos ni las
asignaciones: las pruebas automáticas comprueban las rutas y los datos con un
cliente simulado. La copia sin conexión tampoco se ha probado en un dispositivo; SQLite no
se ejecuta en las pruebas automáticas, que usan una copia en memoria.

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
| Sesión vencida o cuenta inactiva durante el uso | muestra el error de sincronización y sigue dentro | vuelve al inicio de sesión y explica el motivo | no mostrar datos de una sesión no válida |
| Actualización al entrar | pide los datos otra vez justo después de iniciar sesión | la primera llega a los 15 s o al navegar | los datos acaban de cargarse |
| Accesos rápidos y alertas recientes sin permiso | se muestran | se ocultan | no ofrecer destinos sin acceso |
| Estados en español | algunos en inglés, como "out-of-range" o "disconnected" | traducidos | un solo idioma |
| Opciones del filtro de estado | valor del servidor | mismo nombre que la etiqueta, en el idioma de la app | un solo idioma |
| Color del texto de las etiquetas de estado | el mismo tono del fondo | tono más oscuro o más claro según el tema | contraste mínimo 4.5:1 |
| Error al actualizar dentro de una lista | además del aviso, un texto técnico en la lista | solo el aviso con reintento | un único mensaje traducido |
| Exportar CSV | abre la hoja para compartir | copia al portapapeles y lo indica | sin dependencias ni código nativo propio |
| Campos excluidos del CSV | contraseña y token | también `resourceIds` y `facilityIds`, y los privados dentro de objetos anidados | exportar solo lo que se puede ver |
| Textos del CSV que parecen fórmulas | se copian tal cual | se les antepone un apóstrofo, también tras espacios, caracteres de control o invisibles, y tras un tabulador o salto de línea; los números, incluidos los negativos, no cambian | evitar que una hoja de cálculo los ejecute |
| Error de una acción | texto bajo la lista | aviso descartable bajo la barra superior, con el mensaje del servidor si rechaza la operación | no queda fuera de la vista |
| Fallo de red al enviar una acción | mensaje de conexión | además, avisa que el cambio pudo guardarse | evitar repetirlo sin revisar |
| Guardado sin poder actualizar la lista | muestra el error | "Guardado; no se pudo actualizar la lista" | repetir un alta duplicaría datos |
| Acción rechazada | no actualiza los datos | los pide de nuevo | mostrar el estado actual |
| Estados "escalated" y "completed-simulated" en español | como los escribe el servidor | "Escalado" y "Completado (simulado)" | un solo idioma |
| Datos sin conexión | en el modo con API no guarda registros en el dispositivo | copia de solo lectura de sensores, equipos y alertas, con su fecha | consultar durante un corte |
| Nombre de un equipo nuevo | exige que no esté vacío | exige de 3 a 120 caracteres, como la API | evitar un envío que se rechaza |
| Descripción de un incidente | se envía sin revisar | exige de 8 a 500 caracteres, como la API | evitar un envío que se rechaza |
| Alta rechazada | texto del error bajo el formulario | aviso superior con el mensaje del servidor; el formulario se conserva | un mensaje traducido |
| Lectura rechazada tras guardar los límites | muestra el error técnico | aclara que la configuración se guardó y la lectura no | saber qué quedó guardado |
| Editor sin conexión | permite intentar guardar | sigue abierto con "Save" desactivado | no perder lo escrito |
| Estados en el editor de equipos | valor del servidor | nombre traducido | un solo idioma |
| Confirmar un borrado | el diálogo espera la respuesta | se cierra; el progreso y el resultado se ven en la pantalla | un solo lugar para los avisos |

| Términos y condiciones | no existen | se muestran al registrarse (borrador en español) y se exige aceptarlos | requisito de la entrega |
| Cuenta creada | diálogo de cuenta pendiente | aviso en la pantalla de registro, con la referencia | el mismo contenido |
| Registro enviado | permite salir mientras espera | no se puede salir hasta la respuesta | no perder la referencia |
| Correo en el perfil | exige un proveedor conocido aunque no cambie | solo avisa si se cambia; nunca se envía | la API no admite cambiarlo |
| Edad en el perfil | de 1 a 120 | de 18 a 120, como la API | evitar un envío que se rechaza |
| Cargo vacío | se rellena con la clave del rol y se envía | se muestra y se envía vacío | no inventar datos |
| Error al guardar el perfil | mensaje general de servidor no disponible | motivo del servidor o de la red | saber qué corregir |
| Correo de una invitación | se envía sin revisar | se revisa el formato | evitar un envío que se rechaza |
| Error al cancelar una invitación | no se muestra | se muestra y se actualizan los datos | saber qué pasó |
| Salir con cambios de acceso sin guardar | pregunta con el botón de retroceso; al cambiar de pestaña se pierden | pregunta en ambos casos, también por asignaciones | no perder cambios |
| Editor de acceso mientras guarda | permite seguir cambiando | los controles se desactivan | no confundir lo enviado |
| Empresa sin suscripción | pantalla vacía | mensaje que lo indica | explicar el vacío |
| Estados de usuarios e invitaciones en español | algunos como los escribe el servidor | traducidos | un solo idioma |

| Términos en inglés | no existen | borrador equivalente al español, según el idioma de la app | la app es bilingüe |
| Consola: recibos del resumen | cuenta las suscripciones bajo "Próximos" | cuenta los recibos próximos | el número coincide con su descripción |
| Consola: volver desde las secciones de "Más" | regresa al resumen | regresa a "Más", con botón de retroceso | seguir el camino recorrido |
| Consola: escalar una alerta | se ofrece y el servidor la rechaza | no se ofrece | la API exige una empresa |
| Consola: lectura fuera de rango | se envía; probablemente se guarda sin alerta y responde con error | no se envía y se explica | no dejar el registro a medias |
| Consola: sedes al editar un equipo | las de todas las empresas | las de la empresa del equipo | la API rechaza las demás |
| Consola: configuración | campos editables que no se guardan | valores de solo lectura | no aparentar que se guarda |
| Consola: error al actualizar | texto en la pantalla | aviso sin botón de reintento; también se muestra la copia sin conexión | mismo comportamiento que el resto de la app |
| Consola: nombres de las listas | algunas muestran la clave, como "incidents" | traducidos | un solo idioma |

## Portapapeles y cierre de sesión

El CSV copiado **permanece en el portapapeles del dispositivo después de cerrar
sesión** o de cerrar la app. Otras apps pueden leerlo hasta que se copie otra cosa
o el sistema lo borre. La app no vacía el portapapeles.

## Pendiente

- Probar contra la API lo indicado en "Sin probar contra la API".
- Aprobar los términos en los dos idiomas y completar sus datos.
- Probar con cuentas reales los demás roles.
- Probar los flujos en un dispositivo físico.
- Probar la consola de plataforma con una cuenta real de administrador.
- Distribuir la app con Firebase App Distribution e instalarla desde allí.
