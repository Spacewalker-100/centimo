# Spec 001 — MVP de Céntimo

- **Estado:** Aprobada (01-12-2026)
- **Fecha:** 01-12-2026
- **Última revisión:** 01-12-2026 — análisis de consistencia (ver §9)
- **Autor:** Spacewalker-100

## 1. Problema

Muchas personas en Chile no saben en qué se les va el sueldo. Las apps de finanzas existentes suelen estar pensadas para otros países (moneda, categorías, formatos) o son demasiado complejas. Se necesita una herramienta simple para registrar gastos, fijar presupuestos y ver de un vistazo cómo va el mes.

## 2. Usuario objetivo

Persona adulta en Chile, con ingresos mensuales (sueldo u honorarios), que quiere ordenar sus gastos sin aprender contabilidad. Usa principalmente el computador o el celular desde el navegador.

## 3. Objetivos del MVP

1. Registrar un gasto en menos de 15 segundos.
2. Saber en todo momento cuánto queda del presupuesto de cada categoría en el mes.
3. Ver gráficamente en qué categorías se concentra el gasto.
4. Proteger los datos financieros del usuario y cumplir la Ley 21.719 de protección de datos personales.

## 4. Historias de usuario y criterios de aceptación

### HU-01 — Registro e inicio de sesión
**Como** usuario, **quiero** crear una cuenta e iniciar sesión con mi correo, **para** que mis datos sean privados.

- [ ] Puedo registrarme con correo y contraseña (mínimo 8 caracteres).
- [ ] Antes de registrarme puedo leer la política de privacidad y debo aceptarla para crear la cuenta.
- [ ] Debo confirmar mi correo antes de poder iniciar sesión.
- [ ] Puedo iniciar y cerrar sesión.
- [ ] Puedo recuperar mi contraseña mediante un enlace enviado a mi correo.
- [ ] Registro, inicio de sesión y recuperación están protegidos con captcha.
- [ ] Si no he iniciado sesión, cualquier ruta privada me redirige al login.
- [ ] Nunca puedo ver datos de otro usuario (garantizado por RLS, no solo por la interfaz).

### HU-02 — Registrar movimientos
**Como** usuario, **quiero** registrar ingresos y gastos, **para** llevar el control de mi plata.

- [ ] Un movimiento tiene: tipo (ingreso/gasto), monto en CLP, fecha, categoría, medio de pago y descripción opcional.
- [ ] El monto es un entero mayor que 0 y menor o igual a $999.999.999.
- [ ] La fecha por defecto es hoy (zona America/Santiago) y no puede ser futura en más de 31 días.
- [ ] Medios de pago: efectivo, débito, crédito, transferencia.
- [ ] Los montos se muestran como `$1.234.567` y las fechas como `dd-mm-aaaa`.
- [ ] Puedo editar y eliminar un movimiento (eliminar pide confirmación).

### HU-03 — Listar y filtrar movimientos
**Como** usuario, **quiero** ver mis movimientos filtrados, **para** revisar en qué gasté.

- [ ] Por defecto veo los movimientos del mes actual, del más reciente al más antiguo.
- [ ] Puedo filtrar por mes, tipo y categoría.
- [ ] Veo el total de ingresos, gastos y saldo del filtro aplicado.

### HU-04 — Categorías
**Como** usuario, **quiero** categorías que reflejen mis gastos reales en Chile, **para** clasificar rápido.

- [ ] Existen categorías predefinidas de gasto: Arriendo/Dividendo, Supermercado, Bencina, TAG y autopistas, Transporte público, Salud (Isapre/Fonasa/farmacia), Servicios básicos, Gastos comunes, Educación, Entretención, Restaurantes y delivery, Ropa, Mascotas, Otros.
- [ ] Existen categorías predefinidas de ingreso: Sueldo, Honorarios, Bonos, Otros ingresos.
- [ ] Puedo crear, renombrar y eliminar categorías propias (no las predefinidas).
- [ ] No puedo crear dos categorías del mismo tipo con el mismo nombre (sin distinguir mayúsculas), ni una que repita el nombre de una predefinida.
- [ ] No puedo cambiar el tipo (ingreso/gasto) de una categoría propia que tenga movimientos.
- [ ] No puedo eliminar una categoría propia que tenga movimientos asociados.

### HU-05 — Presupuestos mensuales
**Como** usuario, **quiero** fijar un presupuesto por categoría y mes, **para** no gastar de más.

- [ ] Puedo definir un monto de presupuesto por categoría de gasto para un mes.
- [ ] Solo existe un presupuesto por categoría y mes.
- [ ] Puedo copiar los presupuestos del mes anterior al mes actual con un clic (los que ya existan en el mes actual no se sobrescriben).
- [ ] Veo para cada presupuesto: gastado, restante y porcentaje usado.
- [ ] Al superar el 80% se muestra en amarillo; al superar el 100%, en rojo.

### HU-06 — Dashboard
**Como** usuario, **quiero** un resumen visual del mes, **para** entender mi situación en segundos.

- [ ] Tarjetas: ingresos del mes, gastos del mes, saldo y % del presupuesto total usado.
- [ ] Gráfico de dona: gasto por categoría del mes.
- [ ] Gráfico de barras: presupuesto vs. gasto real por categoría.
- [ ] Gráfico de líneas: ingresos y gastos de los últimos 6 meses.
- [ ] Si no hay datos, se muestra un estado vacío con un botón para registrar el primer movimiento.

### HU-07 — Verificación en dos pasos (MFA)
**Como** usuario, **quiero** proteger mi cuenta con un segundo factor, **para** que nadie entre aunque conozca mi contraseña.

- [ ] Puedo activar la verificación en dos pasos con una app autenticadora (TOTP), escaneando un código QR.
- [ ] Si la tengo activa, después de la contraseña se me pide el código de 6 dígitos.
- [ ] Si la tengo activa, sin el segundo factor no puedo leer ni modificar mis datos (garantizado en la BD, no solo en la interfaz).
- [ ] Puedo desactivarla, previa verificación con un código válido.

### HU-08 — Eliminar mi cuenta y mis datos
**Como** usuario, **quiero** eliminar mi cuenta, **para** ejercer mi derecho de supresión (Ley 21.719).

- [ ] Desde la configuración de la cuenta puedo solicitar eliminarla.
- [ ] Antes de eliminar debo confirmar con mi contraseña (y mi código MFA, si lo tengo activo) y escribir la palabra `ELIMINAR`.
- [ ] Se eliminan de forma inmediata e irreversible mi cuenta, movimientos, categorías propias y presupuestos.
- [ ] Al terminar se cierra mi sesión y veo un mensaje de confirmación.

## 5. Requisitos no funcionales

- **Seguridad:**
  - RLS en todas las tablas, con políticas probadas automáticamente (pgTAP).
  - Contraseñas, MFA y sesiones gestionadas por Supabase Auth; límites de intentos activos.
  - Sin claves privadas en el frontend ni en el repo; solo la clave pública de Supabase.
  - Validación en el cliente (Zod) y en la BD (constraints y triggers).
  - Cabeceras de seguridad HTTP en producción (CSP, HSTS, `X-Frame-Options`, `Referrer-Policy`).
  - No se registran montos ni descripciones en logs.
- **Privacidad (Ley 21.719):**
  - Solo se guardan los datos necesarios (minimización).
  - Política de privacidad publicada y aceptada al registrarse.
  - El usuario puede eliminar su cuenta y todos sus datos (HU-08); puede corregirlos editándolos.
  - Datos alojados en la región de Supabase más cercana a Chile (São Paulo).
- **Rendimiento:** el dashboard carga en menos de 2 segundos con 1.000 movimientos (verificado con una prueba automatizada).
- **Accesibilidad:** formularios navegables con teclado; contraste AA; los gráficos tienen un resumen en texto (verificado con axe en los tests e2e).
- **Responsive:** usable desde 360 px de ancho (verificado en los tests e2e).

## 6. Fuera de alcance del MVP

- Inicio de sesión con proveedores externos (Google, Apple) y enlace mágico.
- Varias billeteras o cuentas por usuario (el medio de pago cubre el caso).
- Backend propio o API gateway propio (Supabase cumple ese rol).
- Montos en UF o moneda extranjera.
- Compras en cuotas con tarjeta de crédito.
- Importar cartolas bancarias (Excel/CSV).
- Gastos compartidos con otras personas.
- App móvil nativa.
- Movimientos recurrentes automáticos.

## 7. Ideas para versiones futuras

- v1.1: exportar datos (CSV), para los derechos de acceso y portabilidad; inicio de sesión con Google.
- v1.2: importar cartola en Excel/CSV.
- v1.3: cuotas de tarjeta de crédito y gastos recurrentes (arriendo, plan celular).
- v1.4: montos en UF con valor diario.
- v2.0: metas de ahorro.

## 8. Decisiones sobre preguntas abiertas

| Pregunta | Decisión | Fecha |
|---|---|---|
| ¿Login solo con correo y contraseña, o también enlace mágico / Google? | Correo y contraseña + MFA opcional (TOTP) en el MVP. Google pasa a v1.1. | 01-12-2026 |
| ¿Varias billeteras o cuentas? | No en el MVP. | 01-12-2026 |
| ¿Eliminar cuenta en el MVP? | Sí, por la Ley 21.719 (HU-08). | 01-12-2026 |

## 9. Historial de cambios

| Fecha | Cambio |
|---|---|
| 01-12-2026 | Versión inicial. |
| 01-12-2026 | Aprobada por el dueño del producto. Revisión: se agregan HU-07 (MFA) y HU-08 (eliminar cuenta), recuperación de contraseña, captcha, política de privacidad, reglas de nombres y tipos de categorías, y criterios verificables de rendimiento, accesibilidad y seguridad. Se cierran las preguntas abiertas. |
