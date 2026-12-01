# Distribución con Firebase App Distribution

Entrega el APK a un grupo de testers. La carga se hace a mano en la consola de
Firebase: la app **no** incluye el SDK de Firebase, no necesita
`google-services.json` y no agrega dependencias.

## Antes de distribuir

1. **Términos y condiciones.** Hoy son un borrador. Para publicar la versión
   final, en `lib/identity_access/domain/terms.dart`:
   - aprobar el texto en español y en inglés;
   - completar en ambos idiomas la fecha, el nombre del equipo, el correo de
     contacto, el proveedor de alojamiento con su región y flujo transfronterizo,
     y el plazo de conservación;
   - confirmar la versión vigente de los códigos de ética citados;
   - cambiar la versión y marcar `isDraft: false`. Las pruebas fallan si queda
     algún dato entre corchetes.
2. **Pruebas en un celular físico** de los flujos que se van a mostrar.

## Compilar

Se necesita JDK 21: el Java incluido en versiones recientes de Android Studio no
es compatible con la versión de Gradle del proyecto.

```
flutter config --jdk-dir <carpeta del JDK 21>
```

1. Subir `version` en `pubspec.yaml`. El número que sigue a `+` es el código de
   versión de Android y debe aumentar en cada entrega.
2. Verificar y compilar:

   ```
   flutter analyze
   flutter test
   flutter build apk --release
   ```

3. El archivo queda en `build/app/outputs/flutter-apk/app-release.apk`.

### Firma

El APK se firma con la **clave de depuración** de la computadora que compila
(`~/.android/debug.keystore`). Para esta entrega:

- compilar siempre en la misma computadora: un APK firmado en otra no actualiza
  el que ya está instalado y obliga a desinstalarlo;
- guardar una copia de esa clave fuera del repositorio y no compartirla;
- esta firma no sirve para publicar en Google Play.

## Subir el APK

1. En la consola de Firebase, crear un proyecto. Google Analytics no es
   necesario.
2. Registrar una app Android con el nombre de paquete
   `pe.edu.upc.safelab.flutter`, que no se puede cambiar después. Omitir los
   pasos para agregar el SDK.
3. Abrir **App Distribution** y, en la pestaña de versiones, arrastrar el APK.
4. Agregar los testers o un grupo, escribir las notas de la versión y
   distribuir.

Los nombres de los menús de la consola pueden cambiar.

## Testers

- Reciben una invitación por correo y tienen 30 días para aceptarla.
- Android pide permitir la instalación de apps de esa fuente.
- Cada versión está disponible durante 150 días.
- Necesitan una cuenta activa de SafeLab. La primera petición puede tardar
  mientras el servidor despierta; conviene abrir antes
  `https://safelab-platform-api.onrender.com/api/v1/health`.

## Comprobar la entrega

Instalar la app desde la invitación en un celular, iniciar sesión, recorrer las
pantallas del rol y guardar capturas como evidencia.

## Notas de la versión sugeridas

> SafeLab Flutter 0.4.0: inicio de sesión y registro, sensores, alertas,
> incidentes, equipos y mantenimiento, cumplimiento, control remoto simulado,
> reportes, auditoría, administración de la empresa y consola de plataforma.
> Los términos y condiciones son un borrador.
