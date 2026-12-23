# JULIO KEY para iPhone

Esta versión personal permite generar y verificar licencias sin conexión. Conserva el formato de Windows. El proyecto requiere iOS 15 o posterior y Xcode moderno. El límite es la versión de iOS instalada en el teléfono.

## Probar en tu iPhone

1. Pasa únicamente el ZIP del proyecto a un Mac y descomprímelo. Abre JulioKey.xcodeproj con Xcode.
2. En Xcode → Settings → Accounts agrega tu cuenta de Apple. Selecciona el proyecto y luego el destino JulioKey → Signing & Capabilities. Elige tu equipo, activa la firma automática y escribe un identificador único, por ejemplo com.tunombre.juliokey.
3. Conecta tu iPhone, selecciónalo como destino y pulsa ▶. Si lo solicita, activa el modo desarrollador en el iPhone.
4. En la app pulsa el engranaje → Importar archivo privado. Selecciona tu archivo original activation-secret.key de 32 bytes desde Archivos. Transfiérelo por separado solo a tu iPhone de confianza, por ejemplo mediante una unidad USB personal. Conserva el original de Windows y retira del teléfono la copia usada para importar.
5. Introduce el código del dispositivo, elige el plazo y pulsa Generar clave. Verificar permite consultar el estado. El plazo termina a medianoche UTC. Copiar guarda la licencia en el portapapeles local durante dos minutos.

El archivo privado permite emitir licencias. Nunca lo agregues al proyecto ni lo envíes a clientes. La app guarda una copia en el llavero del dispositivo y pide autorización para usarla. Requiere un código de desbloqueo. Si lo desactivas, puedes tener que volver a importar el archivo. Eliminar del iPhone solo quita la copia del llavero.

## Comprobar y exportar

Desde Terminal, en esta carpeta, ejecuta `bash comprobar.sh` para contrastar dos ejemplos ficticios de Windows y compilar para simulador.

Para una IPA de desarrollo necesitas certificados y perfiles de tu equipo que permitan exportar y que incluyan el dispositivo. En Xcode selecciona un destino físico, Product → Archive → Distribute App y elige la distribución de desarrollo para dispositivos registrados. Si ya tienes la firma configurada, también puedes ejecutar `bash crear-ipa.sh TU_TEAM_ID com.tunombre.juliokey` con los datos reales de tu equipo. Busca el resultado dentro de Salida. Una cuenta personal gratuita puede servir para probar con ▶ aunque no permita la exportación.

No se incluyen certificados, claves privadas ni una IPA firmada. La aplicación no se ha probado en hardware de Apple desde Windows.
