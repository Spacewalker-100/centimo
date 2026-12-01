# Céntimo

Panel de finanzas personales para usuarios en Chile: registra ingresos y gastos en pesos chilenos, fija presupuestos mensuales por categoría y revisa de un vistazo cómo va el mes.

> **Estado:** en desarrollo. El MVP está especificado y la implementación recién comienza.

## ¿Por qué?

Muchas apps de finanzas están pensadas para otros países (moneda, categorías, formatos) o son demasiado complejas. Céntimo busca ser simple y local: montos en CLP (`$1.234.567`), fechas `dd-mm-aaaa` y categorías como Bencina, TAG y autopistas, Gastos comunes o Isapre/Fonasa.

## Funcionalidades del MVP

- **Cuenta privada:** registro e inicio de sesión con correo, verificación en dos pasos (TOTP) y captcha; cada usuario ve solo sus datos.
- **Control de tus datos:** puedes eliminar tu cuenta y todos tus datos cuando quieras (Ley 21.719).
- **Movimientos:** ingresos y gastos con monto, fecha, categoría, medio de pago y descripción.
- **Filtros:** por mes, tipo y categoría, con totales de ingresos, gastos y saldo.
- **Categorías:** predefinidas para Chile, más categorías propias.
- **Presupuestos mensuales:** por categoría, con alertas al 80% y al 100% y copia desde el mes anterior.
- **Dashboard:** tarjetas de resumen y gráficos de gasto por categoría, presupuesto vs. gasto real y evolución de los últimos 6 meses.

Fuera del MVP: UF y moneda extranjera, cuotas de tarjeta, importación de cartolas, gastos compartidos y app nativa. El detalle está en [specs/001-mvp/spec.md](specs/001-mvp/spec.md).

## Stack

- React 19 + TypeScript + Vite
- Tailwind CSS v4
- React Router, TanStack Query, React Hook Form
- Chart.js (react-chartjs-2)
- Supabase: PostgreSQL, Auth (MFA), Row Level Security y Edge Functions
- Zod para validación
- Vitest, Testing Library, pgTAP y Playwright (+ axe) para tests
- GitHub Actions, Vercel y Dependabot

## Desarrollo local

> Estos pasos aplicarán cuando exista el código base (primeras tareas del MVP).

Requisitos: Node.js, [Supabase CLI](https://supabase.com/docs/guides/cli) y Docker.

```bash
npm install
supabase start                 # base de datos local
cp .env.example .env           # completa con los valores que entrega `supabase start`
npm run dev
```

Otros comandos:

```bash
npm run lint
npm run typecheck
npm run test
npm run test:e2e
supabase test db               # tests de RLS
```

## Seguridad y privacidad

- Row Level Security activado en todas las tablas con datos de usuario.
- Solo se usa la clave pública (anon) de Supabase en el frontend; ninguna clave privada vive en el repositorio.
- Validación en el cliente (Zod) y en la base de datos (`check constraints` y triggers).
- Verificación en dos pasos exigida también en la base de datos, cabeceras de seguridad HTTP y eliminación completa de la cuenta.

## Cómo se desarrolla

El proyecto sigue Spec-Driven Development: primero se escribe la especificación y luego se implementa tarea por tarea.

- [spec.md](specs/001-mvp/spec.md): historias de usuario y criterios de aceptación.
- [plan.md](specs/001-mvp/plan.md): arquitectura y modelo de datos.
- [tasks.md](specs/001-mvp/tasks.md): tareas y avance.

## Hoja de ruta

- v1.1: exportar datos (CSV) e inicio de sesión con Google
- v1.2: importar cartola en Excel/CSV
- v1.3: cuotas de tarjeta y gastos recurrentes
- v1.4: montos en UF
- v2.0: metas de ahorro
