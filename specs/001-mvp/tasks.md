# Tareas — Spec 001 MVP

Marca cada tarea con `[x]` al terminarla y usa su ID en el commit.
Formato: `ID — descripción · Agente · Depende de`

## Fase 0 — Preparación

- [ ] **T01** — Crear proyecto con Vite (React + TypeScript strict) y estructura de carpetas del plan · `frontend` · —
- [ ] **T02** — Configurar Tailwind, ESLint, Prettier, Vitest y scripts `lint`, `typecheck`, `test` · `frontend` · T01
- [ ] **T03** — `supabase init`, configurar proyecto local y `.env.example` · `dba` · T01
- [ ] **T04** — Workflow de GitHub Actions: lint + typecheck + test en push y PR · `qa` · T02

## Fase 1 — Base de datos

- [ ] **T05** — Migración: tablas `categories`, `transactions`, `budgets` con constraints e índices · `dba` · T03
- [ ] **T06** — Triggers: `updated_at`, coherencia `kind` movimiento/categoría, presupuestos solo en categorías de gasto · `dba` · T05
- [ ] **T07** — Políticas RLS según plan §3 · `dba` · T05
- [ ] **T08** — Seed de categorías predefinidas (HU-04) · `dba` · T05
- [ ] **T09** — Vistas `monthly_summary` y `monthly_category_spend` (`security_invoker`) · `dba` · T05
- [ ] **T10** — Tests pgTAP de RLS (aislamiento entre usuarios, categorías predefinidas de solo lectura) · `qa` · T07
- [ ] **T11** — Generar `src/types/database.ts` · `dba` · T09
- [ ] **T12** — 🔒 Revisión de seguridad de la Fase 1 · `revisor-seguridad` · T10

## Fase 2 — Autenticación

- [ ] **T13** — Cliente Supabase (`src/lib/supabase.ts`) y proveedor de sesión · `frontend` · T11
- [ ] **T14** — Pantallas de registro, login y logout (HU-01) · `frontend` · T13
- [ ] **T15** — Rutas protegidas y layout principal con navegación · `frontend` · T14

## Fase 3 — Movimientos

- [ ] **T16** — Utilidades `formatCLP`, `formatDate`, `dates.ts` + tests unitarios · `frontend` + `qa` · T02
- [ ] **T17** — Esquema Zod y formulario crear/editar movimiento (HU-02) · `frontend` · T15, T16
- [ ] **T18** — Listado con filtros por mes, tipo y categoría + totales (HU-03) · `frontend` · T17
- [ ] **T19** — Eliminar movimiento con confirmación · `frontend` · T18
- [ ] **T20** — Gestión de categorías propias (HU-04) · `frontend` · T15

## Fase 4 — Presupuestos

- [ ] **T21** — CRUD de presupuestos por mes y categoría (HU-05) · `frontend` · T20
- [ ] **T22** — Copiar presupuestos del mes anterior · `frontend` · T21
- [ ] **T23** — Indicadores de uso (gastado, restante, %, colores 80/100%) + tests · `frontend` + `qa` · T21

## Fase 5 — Dashboard

- [ ] **T24** — Tarjetas KPI del mes (HU-06) · `frontend` · T09, T15
- [ ] **T25** — Gráfico dona por categoría · `frontend` · T24
- [ ] **T26** — Gráfico barras presupuesto vs. real · `frontend` · T24
- [ ] **T27** — Gráfico líneas últimos 6 meses · `frontend` · T24
- [ ] **T28** — Estados vacíos y resumen en texto de cada gráfico (accesibilidad) · `frontend` · T25–T27

## Fase 6 — Cierre

- [ ] **T29** — Test e2e Playwright: registro → gasto → presupuesto → dashboard · `qa` · T28
- [ ] **T30** — 🔒 Revisión de seguridad final · `revisor-seguridad` · T29
- [ ] **T31** — Deploy: Supabase Cloud + Vercel conectados al repo · `dba` + `frontend` · T30
- [ ] **T32** — Actualizar README con capturas y URL pública · `frontend` · T31
