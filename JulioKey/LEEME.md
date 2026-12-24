# JULIO KEY para iPhone

Versión personal que genera y verifica licencias sin conexión. Conserva el formato de Windows. Requiere iOS 15 o posterior.

## Cómo funciona

El secreto compartido con JULIO VIP (el mismo de `activation-secret.key`) va **incrustado en la app**, así que no hace falta importar ningún archivo: se abre, se escribe el código del dispositivo, se elige la vigencia y se pulsa **Generar clave**.

**Importante:** al llevar el secreto dentro, esta IPA sirve solo para uso personal. No la compartas, no la publiques y no la instales en teléfonos de clientes: quien la tenga puede generar claves válidas. Tu copia de `activation-secret.key` en la PC sigue siendo la del generador de Windows.

## Probar en tu iPhone

1. En la PC, ejecutá `bash comprobar.sh` si tenés Mac (opcional) o directamente compilá desde GitHub Actions.
2. Firmá la IPA `JULIO-KEY-unsigned.ipa` con esing e instalala en el iPhone.
3. Abrí **JULIO KEY**, escribí el código de 8 caracteres que muestra la app a activar (por ejemplo `A1B2-C3D4`), elegí la vigencia y pulsá **Generar clave**.
4. Pulsá **Copiar** (la clave queda en el portapapeles local 2 minutos) y pegala en la pantalla de activación de JULIO VIP.
5. **Verificar** permite consultar el estado de una clave para un dispositivo. El plazo termina a medianoche UTC.

## Compilar desde el repo

El workflow `.github/workflows/build-juliokey.yml` compila la app sin firmar y sube el artefacto **`JULIO-KEY-ipa`**. Después se firma con esing como cualquier IPA.

Los scripts `comprobar.sh` y `crear-ipa.sh` sirven si algún día compilás en una Mac con Xcode.

No se incluyen certificados ni claves privadas. La aplicación no se ha probado en hardware de Apple desde Windows.
