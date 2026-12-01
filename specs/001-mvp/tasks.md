# Tareas — Spec 001 MVP

Marca cada tarea con `[x]` al terminarla y usa su ID en el commit.
Formato: `ID — descripción · Agente · Depende de`
Rama por fase: `fase-N/<nombre>`; al cerrar la fase, PR a `main` con aprobación del dueño.
Las tareas marcadas `usuario` requieren una acción del dueño del producto (cuentas, secretos, configuración en GitHub o Supabase).

## Fase 0 — Preparación · rama `fase-0/preparacion`

- [ ] **T01** — Crear proyecto con Vite (React 19 + TypeScript strict) y estructura de carpetas del plan §5 · `frontend` · —
- [ ] **T02** — Configurar Tailwind v4, ESLint (incl. `no-console`), Prettier, Vitest y scripts `lint`, `typecheck`, `test`, `build` · `frontend` · T01
- [ ] **T03** — `supabase init` y `config.toml` de Auth (contraseña ≥ 8, confirmación de correo, MFA TOTP, rate limits, URLs de redirección); confirmar nombre de la clave pública y ajustar `.env.example` · `dba` · T01
- [ ] **T04** — Workflow `ci.yml`: lint + typecheck + test + build en push y PR · `qa` · T02
- [ ] **T05** — Dependabot (npm y Actions) y plantilla de PR con checklist de la definición de "terminado" · `qa` · T04
- [ ] **T06** — Proteger `main` en GitHub (PR obligatorio y CI en verde) · `usuario` · T04

## Fase 1 — Base de datos · rama `fase-1/base-de-datos`

- [ ] **T07** — Migración: tablas `categories`, `transactions`, `budgets` con constraints, índices y FK `on delete cascade` a `auth.users` (plan §3) · `dba` · T03
- [ ] **T08** — Triggers: `updated_at`, coherencia `kind` movimiento/categoría, bloqueo de cambio de `kind` con movimientos, presupuestos solo de gasto, fecha ≤ hoy + 31 días (America/Santiago), nombre no repite una predefinida · `dba` · T07
- [ ] **T09** — Políticas RLS (plan §4.1) con `with check`, "categoría visible" y revocación a `anon`; política restrictiva de MFA (plan §4.2) · `dba` · T07
- [ ] **T10** — Migración de categorías predefinidas (HU-04) · `dba` · T07
- [ ] **T11** — Vistas `monthly_summary` y `monthly_category_spend` (`security_invoker`) · `dba` · T07
- [ ] **T12** — RPC `copy_previous_month_budgets` · `dba` · T09
- [ ] **T13** — Tests pgTAP: aislamiento entre usuarios, categorías predefinidas de solo lectura, `anon` sin acceso, triggers, MFA `aal1`/`aal2`, cascade al borrar usuario, RPC · `qa` · T08–T12
- [ ] **T14** — Generar `src/types/database.ts` · `dba` · T11, T12
- [ ] **T15** — Agregar a `ci.yml`: `supabase test db` y verificación de tipos actualizados · `qa` · T04, T13, T14
- [ ] **T16** — 🔒 Revisión de seguridad de la Fase 1 · `revisor-seguridad` · T15

## Fase 2 — Autenticación y cuenta · rama `fase-2/autenticacion`

- [ ] **T17** — Cliente Supabase (`src/lib/supabase.ts`) y proveedor de sesión · `frontend` · T14
- [ ] **T18** — Rutas protegidas y layout principal con navegación · `frontend` · T17
- [ ] **T19** — Página de política de privacidad (texto entregado por el dueño) · `frontend` · T18
- [ ] **T20** — Registro (con aceptación de la política), confirmación de correo, login, logout y recuperación de contraseña (HU-01) · `frontend` · T19
- [ ] **T21** — Captcha Turnstile en registro, login y recuperación · `frontend` · T20
- [ ] **T22** — Crear el sitio de Turnstile y cargar la clave secreta en Supabase · `usuario` · T21
- [ ] **T23** — MFA TOTP: activar con QR, pedir código al iniciar sesión, desactivar (HU-07) · `frontend` · T20
- [ ] **T24** — Edge Function `delete-account` (plan §4.4) + test · `dba` · T09
- [ ] **T25** — Pantalla de configuración de cuenta y flujo de eliminación con reautenticación (HU-08) · `frontend` · T23, T24
- [ ] **T26** — Tests de componentes de auth, MFA y eliminación de cuenta · `qa` · T25

## Fase 3 — Movimientos · rama `fase-3/movimientos`

- [ ] **T27** — Utilidades `formatCLP`, `formatDate` y `dates.ts` · `frontend` · T02
- [ ] **T28** — Tests unitarios de `format.ts` y `dates.ts` · `qa` · T27
- [ ] **T29** — Esquema Zod y formulario crear/editar movimiento (HU-02) · `frontend` · T18, T27
- [ ] **T30** — Listado con filtros por mes, tipo y categoría + totales (HU-03) · `frontend` · T29
- [ ] **T31** — Eliminar movimiento con confirmación · `frontend` · T30
- [ ] **T32** — Gestión de categorías propias (HU-04) · `frontend` · T18
- [ ] **T33** — Tests de esquemas Zod y formularios de movimientos y categorías · `qa` · T31, T32

## Fase 4 — Presupuestos · rama `fase-4/presupuestos`

- [ ] **T34** — CRUD de presupuestos por mes y categoría (HU-05) · `frontend` · T32
- [ ] **T35** — Copiar presupuestos del mes anterior (usa la RPC de T12) · `frontend` · T34
- [ ] **T36** — Indicadores de uso (gastado, restante, %, colores 80/100%) · `frontend` · T34
- [ ] **T37** — Tests de cálculos e indicadores de presupuesto · `qa` · T35, T36

## Fase 5 — Dashboard · rama `fase-5/dashboard`

- [ ] **T38** — Tarjetas KPI del mes (HU-06) · `frontend` · T11, T18
- [ ] **T39** — Gráfico dona por categoría · `frontend` · T38
- [ ] **T40** — Gráfico barras presupuesto vs. real · `frontend` · T38
- [ ] **T41** — Gráfico líneas últimos 6 meses · `frontend` · T38
- [ ] **T42** — Estados vacíos y resumen en texto de cada gráfico (accesibilidad) · `frontend` · T39–T41

## Fase 6 — Cierre · rama `fase-6/cierre`

- [ ] **T43** — Cabeceras de seguridad en `vercel.json` (plan §4.5) · `frontend` · T42
- [ ] **T44** — E2E Playwright: registro → gasto → presupuesto → dashboard → eliminar cuenta, con axe y viewport 360 px; workflow `e2e.yml` · `qa` · T42
- [ ] **T45** — Prueba de rendimiento: seed de 1.000 movimientos y dashboard < 2 s · `qa` · T42
- [ ] **T46** — 🔒 Revisión de seguridad final · `revisor-seguridad` · T43–T45
- [ ] **T47** — Crear proyectos en Supabase Cloud (São Paulo) y Vercel; cargar secretos en GitHub · `usuario` · T46
- [ ] **T48** — Workflow `deploy-db.yml` (`supabase db push` + Edge Functions) y primer despliegue · `dba` · T47
- [ ] **T49** — Conectar Vercel al repo y verificar el despliegue de producción · `frontend` · T48
- [ ] **T50** — Actualizar README con capturas y URL pública · `frontend` · T49
