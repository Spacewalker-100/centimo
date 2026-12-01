# Spec 001 — MVP de Céntimo

- **Estado:** Borrador
- **Fecha:** 01-12-2026
- **Autor:** (tu nombre)

## 1. Problema

Muchas personas en Chile no saben en qué se les va el sueldo. Las apps de finanzas existentes suelen estar pensadas para otros países (moneda, categorías, formatos) o son demasiado complejas. Se necesita una herramienta simple para registrar gastos, fijar presupuestos y ver de un vistazo cómo va el mes.

## 2. Usuario objetivo

Persona adulta en Chile, con ingresos mensuales (sueldo u honorarios), que quiere ordenar sus gastos sin aprender contabilidad. Usa principalmente el computador o el celular desde el navegador.

## 3. Objetivos del MVP

1. Registrar un gasto en menos de 15 segundos.
2. Saber en todo momento cuánto queda del presupuesto de cada categoría en el mes.
3. Ver gráficamente en qué categorías se concentra el gasto.

## 4. Historias de usuario y criterios de aceptación

### HU-01 — Registro e inicio de sesión
**Como** usuario, **quiero** crear una cuenta e iniciar sesión con mi correo, **para** que mis datos sean privados.

- [ ] Puedo registrarme con correo y contraseña (mínimo 8 caracteres).
- [ ] Puedo iniciar y cerrar sesión.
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
- [ ] No puedo eliminar una categoría propia que tenga movimientos asociados.

### HU-05 — Presupuestos mensuales
**Como** usuario, **quiero** fijar un presupuesto por categoría y mes, **para** no gastar de más.

- [ ] Puedo definir un monto de presupuesto por categoría de gasto para un mes.
- [ ] Solo existe un presupuesto por categoría y mes.
- [ ] Puedo copiar los presupuestos del mes anterior al mes actual con un clic.
- [ ] Veo para cada presupuesto: gastado, restante y porcentaje usado.
- [ ] Al superar el 80% se muestra en amarillo; al superar el 100%, en rojo.

### HU-06 — Dashboard
**Como** usuario, **quiero** un resumen visual del mes, **para** entender mi situación en segundos.

- [ ] Tarjetas: ingresos del mes, gastos del mes, saldo y % del presupuesto total usado.
- [ ] Gráfico de dona: gasto por categoría del mes.
- [ ] Gráfico de barras: presupuesto vs. gasto real por categoría.
- [ ] Gráfico de líneas: ingresos y gastos de los últimos 6 meses.
- [ ] Si no hay datos, se muestra un estado vacío con un botón para registrar el primer movimiento.

## 5. Requisitos no funcionales

- **Seguridad:** RLS en todas las tablas; contraseñas gestionadas por Supabase Auth; sin claves privadas en el frontend.
- **Privacidad:** solo se guardan los datos necesarios; el usuario puede eliminar su cuenta y todos sus datos (fase posterior, ver §7).
- **Rendimiento:** el dashboard carga en menos de 2 segundos con 1.000 movimientos.
- **Accesibilidad:** formularios navegables con teclado; contraste AA; los gráficos tienen un resumen en texto.
- **Responsive:** usable desde 360 px de ancho.

## 6. Fuera de alcance del MVP

- Montos en UF o moneda extranjera.
- Compras en cuotas con tarjeta de crédito.
- Importar cartolas bancarias (Excel/CSV).
- Gastos compartidos con otras personas.
- App móvil nativa.
- Movimientos recurrentes automáticos.

## 7. Ideas para versiones futuras

- v1.1: eliminar cuenta y exportar datos (CSV).
- v1.2: importar cartola en Excel/CSV.
- v1.3: cuotas de tarjeta de crédito y gastos recurrentes (arriendo, plan celular).
- v1.4: montos en UF con valor diario.
- v2.0: metas de ahorro.

## 8. Preguntas abiertas

- ¿Login solo con correo y contraseña, o también enlace mágico / Google?
- ¿El usuario necesita varias "billeteras" o cuentas (ej. cuenta corriente y tarjeta)?
