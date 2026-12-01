# Plan técnico — Spec 001 MVP

- **Última revisión:** 01-12-2026 (ver §9)

## 1. Arquitectura

```
[Navegador: React SPA]  ──HTTPS + JWT──>  [Supabase Cloud, región São Paulo]
  - UI y gráficos                           ├─ API gateway (incluido)
  - Validación Zod                          ├─ Auth: correo/contraseña, MFA TOTP, captcha
  - supabase-js (clave pública)             ├─ PostgREST → PostgreSQL + RLS + vistas + RPC
                                            └─ Edge Function `delete-account`
```

- **Sin backend propio ni API gateway propio.** Supabase ya pone un API gateway delante de Auth, PostgREST y las Edge Functions. Un gateway adicional no agregaría seguridad: la autorización se hace dato por dato en PostgreSQL con **RLS**, por eso las políticas se prueban con pgTAP.
- **Ni monolito con servidor propio ni microservicios.** La lógica que necesite servidor se agrega como Edge Functions o funciones SQL, solo cuando una historia de usuario lo requiera:

| Versión | Necesidad | Pieza |
|---|---|---|
| MVP | Eliminar cuenta (requiere privilegios de administrador de Auth) | Edge Function `delete-account` |
| v1.2 | Procesar cartolas Excel/CSV | Edge Function |
| v1.3 | Movimientos recurrentes | `pg_cron` |
| v1.4 | Valor diario de la UF | `pg_cron` + Edge Function |

- Los agregados del dashboard se calculan en la BD mediante **vistas** con `security_invoker = true`, para no traer miles de filas al navegador.

## 2. Stack

| Capa | Tecnología |
|---|---|
| UI | React 19 + TypeScript (strict) + Vite |
| Estilos | Tailwind CSS v4 (plugin `@tailwindcss/vite`, configuración en CSS) |
| Rutas | React Router |
| Estado de servidor | TanStack Query |
| Formularios | React Hook Form + Zod |
| Gráficos | Chart.js vía react-chartjs-2 |
| Backend | Supabase: PostgreSQL, Auth, RLS, Edge Functions (Deno) |
| Captcha | Cloudflare Turnstile (integrado en Supabase Auth) |
| Pruebas | Vitest + Testing Library, pgTAP, Playwright + axe |
| CI/CD | GitHub Actions, Vercel, Dependabot |

Antes de la T03 hay que confirmar si la versión actual de la CLI entrega la clave pública como `anon key` o como `publishable key`, y nombrar la variable de `.env.example` según eso.

## 3. Modelo de datos

Todas las columnas `user_id` son FK a `auth.users(id)` con **`on delete cascade`**, para que eliminar la cuenta elimine todos los datos (HU-08).

### `categories`
| Columna | Tipo | Notas |
|---|---|---|
| id | uuid PK | `gen_random_uuid()` |
| user_id | uuid null FK → auth.users | `null` = categoría predefinida |
| name | text | 1–40 caracteres, sin espacios al inicio ni al final (check) |
| kind | text | `'expense' \| 'income'` (check) |
| icon | text null | nombre de ícono |
| color | text null | hex `#RRGGBB` (check) |
| created_at | timestamptz | default `now()` |

- Índice único `(user_id, kind, lower(name)) NULLS NOT DISTINCT`: no se repiten nombres dentro de las predefinidas ni dentro de las de un usuario.
- Trigger: un usuario no puede crear ni renombrar una categoría con el nombre de una predefinida del mismo tipo.
- Trigger: no se puede cambiar el `kind` si la categoría tiene movimientos o presupuestos.

### `transactions`
| Columna | Tipo | Notas |
|---|---|---|
| id | uuid PK | |
| user_id | uuid FK → auth.users | default `auth.uid()`, not null |
| category_id | uuid FK → categories | `on delete restrict` |
| kind | text | `'expense' \| 'income'`, debe coincidir con la categoría (trigger) |
| amount | bigint | `check (amount > 0 and amount <= 999999999)` |
| occurred_on | date | not null; máximo hoy + 31 días en America/Santiago (**trigger**, no check, porque depende de la fecha actual) |
| payment_method | text | `'cash' \| 'debit' \| 'credit' \| 'transfer'` |
| description | text null | máx. 140 caracteres |
| created_at / updated_at | timestamptz | trigger para `updated_at` |

Índice: `(user_id, occurred_on desc)`.

### `budgets`
| Columna | Tipo | Notas |
|---|---|---|
| id | uuid PK | |
| user_id | uuid FK | default `auth.uid()` |
| category_id | uuid FK → categories | `on delete restrict`; solo categorías de gasto (trigger) |
| month | date | siempre día 1 del mes (`check (extract(day from month) = 1)`) |
| amount | bigint | `check (amount > 0 and amount <= 999999999)` |
| created_at / updated_at | timestamptz | |

Único: `(user_id, category_id, month)`.

### Categorías predefinidas
Se cargan con una **migración** (no con `seed.sql`), porque `seed.sql` no se aplica en Supabase Cloud. `seed.sql` queda solo para datos de prueba locales, que nunca son datos reales.

### Vistas (`security_invoker = true`)
- `monthly_summary`: por usuario y mes → total ingresos, total gastos, saldo.
- `monthly_category_spend`: por usuario, mes y categoría de gasto → total gastado, presupuesto (null si no hay), restante y % usado. Incluye las categorías con gasto sin presupuesto y las con presupuesto sin gasto.

### Funciones
- `copy_previous_month_budgets(target_month date)` — RPC `security invoker`: copia los presupuestos del mes anterior al mes indicado sin sobrescribir los existentes (`on conflict do nothing`). Devuelve cuántos copió.

## 4. Seguridad

### 4.1 Políticas RLS

Todas las políticas son `to authenticated`. Se revocan los permisos de `anon` sobre las tablas, vistas y funciones de `public`.

| Tabla | select | insert (`with check`) | update (`using` + `with check`) | delete |
|---|---|---|---|---|
| categories | `user_id is null or user_id = auth.uid()` | `user_id = auth.uid()` | `user_id = auth.uid()` en ambos | `user_id = auth.uid()` (la FK `restrict` impide borrar con movimientos) |
| transactions | `user_id = auth.uid()` | `user_id = auth.uid()` y categoría visible | igual que insert, en ambos | `user_id = auth.uid()` |
| budgets | `user_id = auth.uid()` | `user_id = auth.uid()` y categoría visible | igual que insert, en ambos | `user_id = auth.uid()` |

- "Categoría visible" = `exists (select 1 from categories c where c.id = category_id and (c.user_id is null or c.user_id = auth.uid()))`. Es necesario porque **las FK se validan sin pasar por RLS**: sin esta condición se podría referenciar la categoría de otro usuario.
- Las categorías predefinidas (`user_id null`) son de solo lectura para todos.
- Se usa `(select auth.uid())` en las políticas para que PostgreSQL lo evalúe una sola vez (rendimiento).

### 4.2 MFA en la base de datos
Política **restrictiva** adicional en las tres tablas: si el usuario tiene un factor MFA verificado, el JWT debe tener `aal = 'aal2'`. Así, una sesión con solo contraseña no accede a los datos aunque se salte la interfaz.

### 4.3 Supabase Auth (`supabase/config.toml` y panel de Supabase Cloud)
- Contraseña mínima de 8 caracteres; confirmación de correo obligatoria.
- MFA TOTP habilitado.
- Captcha Turnstile en registro, login y recuperación (la clave secreta la configura el dueño en el panel; nunca en el repo).
- Límites de intentos (rate limits) activos.
- URLs de redirección permitidas solo para el dominio de producción, los previews y localhost.

### 4.4 Eliminación de cuenta — Edge Function `delete-account`
1. El cliente vuelve a autenticar al usuario (contraseña y, si corresponde, MFA) y llama a la función con su JWT.
2. La función valida el JWT y exige una autenticación reciente (≤ 5 minutos) y `aal2` si el usuario tiene MFA.
3. Llama a `auth.admin.deleteUser(uid)`; las FK `on delete cascade` borran todos sus datos.
4. La clave `service_role` solo existe como variable de entorno de la Edge Function, la gestiona Supabase y nunca llega al frontend ni al repo.
5. No registra datos del usuario en logs, salvo un evento anónimo de "cuenta eliminada".

### 4.5 Frontend y despliegue
- Cabeceras en `vercel.json`: `Content-Security-Policy` (solo el dominio propio, Supabase y Turnstile), `Strict-Transport-Security`, `X-Content-Type-Options`, `X-Frame-Options: DENY`, `Referrer-Policy`, `Permissions-Policy`.
- La sesión la maneja `supabase-js`; no se guardan datos financieros en `localStorage`.
- No hay `console.log` con montos ni descripciones (regla de ESLint `no-console` en producción).

## 5. Estructura del frontend

```
src/
├── app/                 # router, layout, rutas protegidas, proveedor de sesión
├── features/
│   ├── auth/            # registro, login, recuperación, MFA
│   ├── account/         # configuración y eliminar cuenta
│   ├── transactions/    # components, hooks, api, schemas
│   ├── categories/
│   ├── budgets/
│   └── dashboard/
├── pages/legal/         # política de privacidad
├── lib/
│   ├── supabase.ts      # cliente
│   ├── format.ts        # formatCLP, formatDate (dd-mm-aaaa)
│   └── dates.ts         # mes actual en America/Santiago, rangos
└── types/database.ts    # generado por Supabase CLI
supabase/
├── migrations/
├── functions/delete-account/
├── tests/               # pgTAP
└── seed.sql             # solo datos de prueba locales
```

## 6. Estrategia de pruebas

- **Unitarias (Vitest):** `formatCLP`, `formatDate`, `dates.ts`, cálculos de presupuesto, esquemas Zod.
- **BD (pgTAP):**
  - Aislamiento: el usuario A no puede leer, crear, editar ni borrar datos del usuario B, ni referenciar sus categorías.
  - Nadie modifica las categorías predefinidas; `anon` no accede a nada.
  - Triggers: coherencia de `kind`, fecha futura máxima, nombres duplicados, presupuestos solo de gasto.
  - MFA: con un factor verificado y `aal1` no hay acceso.
  - Al borrar un usuario se borran sus datos (cascade).
- **E2E (Playwright):** registro → crear gasto → crear presupuesto → ver dashboard → eliminar cuenta. Incluye axe (accesibilidad) y viewport de 360 px.
- **Rendimiento:** seed de 1.000 movimientos y medición de la carga del dashboard (< 2 s).

## 7. Flujo de trabajo y automatización

### Ramas
- `main` siempre desplegable y protegida: sin commits directos; solo merge por PR con CI en verde.
- Una rama por fase: `fase-N/<nombre>` (ej. `fase-1/base-de-datos`), con un commit por tarea (`feat(T07): …`).
- Al cerrar la fase: PR a `main`, revisión del dueño del producto y merge. Cada push requiere autorización del dueño.
- Cambios de documentación: `docs/<nombre>`.

### GitHub Actions
- `ci.yml` (en cada PR y push): lint · typecheck · test · build · `supabase start` + `supabase test db` · verificación de que `src/types/database.ts` está al día.
- `deploy-db.yml` (merge a `main`): `supabase db push` y despliegue de Edge Functions hacia Supabase Cloud. Usa como secretos de GitHub `SUPABASE_ACCESS_TOKEN`, `SUPABASE_DB_PASSWORD` y el ID del proyecto; nunca la `service_role` key.
- `e2e.yml` (en PR, contra el preview de Vercel o el entorno local).
- Dependabot semanal para npm y GitHub Actions.

### Vercel
Preview automático por PR y producción al hacer merge a `main`.

## 8. Decisiones

| # | Decisión | Motivo |
|---|---|---|
| D1 | Montos como `bigint` en CLP | El peso no usa decimales; evita errores de punto flotante |
| D2 | Sin backend ni API gateway propios | Supabase incluye el gateway; RLS cubre la autorización; menos superficie y costo |
| D3 | Agregados en vistas SQL | Rendimiento del dashboard |
| D4 | Código en inglés, UI en español | Estándar de la industria y portafolio legible |
| D5 | Categorías predefinidas globales (`user_id null`) cargadas por migración | Evita duplicarlas por usuario y asegura que lleguen a producción |
| D6 | No a los microservicios | Un solo dueño, un solo dominio y una BD; la complejidad distribuida no se justifica. Se crece con Edge Functions y `pg_cron` |
| D7 | MFA TOTP exigido también en RLS | Datos financieros sensibles: defensa en profundidad |
| D8 | Eliminación de cuenta en el MVP vía Edge Function | Derecho de supresión (Ley 21.719); requiere privilegios de administrador que no pueden estar en el frontend |
| D9 | React 19 y Tailwind v4 | Versiones estables actuales para un proyecto nuevo |
| D10 | Ramas por fase y PR a `main` | Trazabilidad, CI obligatorio y aprobación del dueño por fase |
| D11 | Región São Paulo | Menor latencia y datos lo más cerca posible de Chile |

## 9. Historial de cambios

| Fecha | Cambio |
|---|---|
| 01-12-2026 | Versión inicial. |
| 01-12-2026 | Revisión: RLS con `with check` y "categoría visible" en presupuestos; `on delete cascade`; categorías predefinidas por migración; `NULLS NOT DISTINCT`; trigger de fecha; MFA en RLS; Edge Function de eliminación de cuenta; cabeceras de seguridad; CI/CD completo; ramas; React 19 y Tailwind v4. |
