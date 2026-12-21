# Verificación opcional de Catculadora Pro

La compilación predeterminada sigue usando Play Billing local. Una lista vacía de compras nunca revoca Pro. Sin verificación online, la app no puede confirmar reembolsos.

Para habilitar la conciliación en una distribución con acceso a Internet

1. Despliega este directorio como función HTTPS de Python 3.12 con punto de entrada `verify`. Usa una identidad de servicio con acceso de lectura a pedidos de la aplicación en Play Console y activa Google Play Android Developer API. Mantén las credenciales fuera de la app.
2. Antes de exponer la función, limita las peticiones y la cuota en el gateway, protege el origen y desactiva el registro de cuerpos y tokens. Actualiza la política de privacidad y la ficha de datos de Play. El servicio recibe el token para consultar purchases.products.get.
3. En esa distribución añade `<uses-permission android:name="android.permission.INTERNET"/>` al manifiesto y compila con `--dart-define=PLAY_VERIFY_URL=https://tu-dominio/verify`. Usa una URL HTTPS propia, sin redirecciones.
4. En pruebas internas comprueba compra, reinicio sin conexión, restauración, reembolso con revocación y recompra. La migración de usuarios Pro existentes necesita una restauración válida para vincular el token. Un token ya desaparecido de Play antes de esa vinculación no se puede recuperar.

El cliente consulta al arrancar y al volver al primer plano. Solo se retira Pro si el servidor confirma el estado cancelado del token vinculado. Se conserva el acceso en errores y respuestas ambiguas. Las compras nuevas requieren confirmación del servidor en esta modalidad. Google Play vuelve a entregar las pendientes de reconocimiento al restaurar. Monitoriza errores antes del plazo de reembolso automático.
