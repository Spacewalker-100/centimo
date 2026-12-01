# Plan técnico — Spec 001 MVP

## 1. Arquitectura

```
[Navegador: React + Vite]  ──HTTPS──>  [Supabase]
   - UI y gráficos                       - Auth (correo/contraseña)
   - Validación Zod                      - PostgreSQL + RLS
   - supabase-js (anon key)              - Vistas para agregados
```

- **Sin backend propio** en el MVP: el frontend habla directo con Supabase. La seguridad recae en **RLS**, por eso las políticas se testean con pgTAP.
- Agregados del dashboard (totales por mes y categoría) se calculan en la BD mediante **vistas** con `security_invoker = true`, para no traer miles de filas al navegador.

## 2. Modelo de datos

### `categories`
| Columna | Tipo | Notas |
|---|---|---|
| id | uuid PK | `gen_random_uuid()` |
| user_id | uuid null FK → auth.users | `null` = categoría predefinida |
| name | text | 1–40 caracteres |
| kind | text | `'expense' \| 'income'` (check) |
| icon | text null | nombre de ícono |
| color | text null | hex `#RRGGBB` |
| created_at | timestamptz | default `now()` |

Único: `(user_id, kind, lower(name))`.

### `transactions`
| Columna | Tipo | Notas |
|---|---|---|
| id | uuid PK | |
| user_id | uuid FK → auth.users | default `auth.uid()`, not null |
| category_id | uuid FK → categories | `on delete restrict` |
| kind | text | `'expense' \| 'income'`, debe coincidir con la categoría (trigger) |
| amount | bigint | `check (amount > 0 and amount <= 999999999)` |
| occurred_on | date | not null |
| payment_method | text | `'cash' \| 'debit' \| 'credit' \| 'transfer'` |
| description | text null | máx. 140 caracteres |
| created_at / updated_at | timestamptz | trigger para `updated_at` |

Índice: `(user_id, occurred_on desc)`.

### `budgets`
| Columna | Tipo | Notas |
|---|---|---|
| id | uuid PK | |
| user_id | uuid FK | default `auth.uid()` |
| category_id | uuid FK → categories | solo categorías de gasto (trigger) |
| month | date | siempre día 1 del mes (`check (extract(day from month) = 1)`) |
| amount | bigint | `check (amount > 0)` |

Único: `(user_id, category_id, month)`.

### Vistas
- `monthly_summary`: por usuario y mes → total ingresos, total gastos, saldo.
- `monthly_category_spend`: por usuario, mes y categoría → total gastado, presupuesto, % usado.

## 3. Políticas RLS

| Tabla | select | insert | update | delete |
|---|---|---|---|---|
| categories | `user_id is null or user_id = auth.uid()` | `user_id = auth.uid()` | propias | propias sin movimientos |
| transactions | `user_id = auth.uid()` | `user_id = auth.uid()` y categoría visible | propias | propias |
| budgets | `user_id = auth.uid()` | `user_id = auth.uid()` | propias | propias |

Las categorías predefinidas (`user_id null`) son de solo lectura para todos.

## 4. Estructura del frontend

```
src/
├── app/                 # router, layout, rutas protegidas
├── features/
│   ├── auth/
│   ├── transactions/    # components, hooks, api, schemas
│   ├── categories/
│   ├── budgets/
│   └── dashboard/
├── lib/
│   ├── supabase.ts      # cliente
│   ├── format.ts        # formatCLP, formatDate (dd-mm-aaaa)
│   └── dates.ts         # mes actual en America/Santiago, rangos
└── types/database.ts    # generado por Supabase CLI
```

- Router: React Router.
- Estado de servidor: TanStack Query (caché e invalidación tras crear/editar).
- Formularios: React Hook Form + Zod.

## 5. Decisiones

| # | Decisión | Motivo |
|---|---|---|
| D1 | Montos como `bigint` en CLP | El peso no usa decimales; evita errores de punto flotante |
| D2 | Sin backend propio | Menos superficie y costo; RLS cubre la autorización |
| D3 | Agregados en vistas SQL | Rendimiento del dashboard |
| D4 | Código en inglés, UI en español | Estándar de la industria y portafolio legible |
| D5 | Categorías predefinidas globales (`user_id null`) | Evita duplicarlas por usuario |

## 6. Estrategia de pruebas

- **Unitarias (Vitest):** `formatCLP`, `formatDate`, cálculos de presupuesto, esquemas Zod.
- **RLS (pgTAP):** el usuario A no puede leer, editar ni borrar datos del usuario B; nadie modifica categorías predefinidas.
- **E2E (Playwright):** registro → crear gasto → crear presupuesto → ver dashboard.

## 7. Despliegue

- Supabase Cloud (plan gratuito) para BD y auth.
- Vercel para el frontend, conectado al repo de GitHub; previews automáticos por PR.
- GitHub Actions: lint, typecheck y tests en cada push y PR.
