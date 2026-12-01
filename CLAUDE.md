# Céntimo — Contexto para Claude Code

Panel de finanzas personales para usuarios en Chile. Proyecto personal, versionado en GitHub, desarrollado con SDD (Spec-Driven Development).

## Cómo trabajar en este repo (SDD)

1. Antes de implementar, lee `specs/001-mvp/spec.md`, `plan.md` y `tasks.md`.
2. Trabaja **una tarea a la vez** de `tasks.md`, en orden, respetando dependencias.
3. Al terminar una tarea, márcala con `[x]` en `tasks.md` y haz un commit con su ID (ej: `feat(T07): crear tablas base`).
4. Trabaja en la rama de la fase (`fase-N/<nombre>`), nunca directo en `main`. Al cerrar la fase se abre un PR a `main`; el push y el merge requieren aprobación del dueño.
5. Si algo requiere cambiar el alcance, **no lo implementes**: propón el cambio en `spec.md` y espera aprobación.
6. Delega según el campo `Agente` de cada tarea (ver sección Agentes).

## Stack

- React 19 + TypeScript (strict) + Vite
- Tailwind CSS v4 (plugin `@tailwindcss/vite`, configuración en CSS; no usar guías de v3)
- React Router, TanStack Query, React Hook Form
- Chart.js vía react-chartjs-2
- Supabase: PostgreSQL, Auth (MFA TOTP, captcha Turnstile), Row Level Security, Edge Functions
- Zod para validación de formularios y datos
- Vitest + Testing Library; pgTAP para RLS; Playwright + axe para e2e
- Sin backend ni API gateway propios: la lógica de servidor va en Edge Functions o funciones SQL (ver plan §1)

## Comandos

```bash
npm run dev          # servidor de desarrollo
npm run build        # build de producción
npm run lint         # ESLint
npm run typecheck    # tsc --noEmit
npm run test         # Vitest
npm run test:e2e     # Playwright

supabase start                       # BD local
supabase db reset                    # reaplica migraciones + seed
supabase migration new <nombre>      # nueva migración
supabase test db                     # tests pgTAP (RLS)
supabase gen types typescript --local > src/types/database.ts
```

## Convenciones

- **Idioma:** código, nombres de tablas y columnas en **inglés**; textos de la interfaz, commits y documentación en **español de Chile**.
- **Montos:** pesos chilenos como **enteros** (`bigint` en BD, `number` entero en TS). Nunca usar decimales ni `float` para dinero.
- **Formato de montos:** `Intl.NumberFormat('es-CL', { style: 'currency', currency: 'CLP' })` → `$1.234.567`. Usar siempre la utilidad `formatCLP` de `src/lib/format.ts`.
- **Fechas:** mostrar en formato `dd-mm-aaaa`; guardar como `date` (ISO `yyyy-mm-dd`). Zona horaria `America/Santiago`. Semana parte el lunes.
- **Componentes:** funcionales, con hooks; un componente por archivo; nombres en PascalCase.
- **Estructura:** `src/features/<feature>/` (components, hooks, api, schemas), `src/lib/` para utilidades compartidas.
- **Commits:** Conventional Commits en español (`feat`, `fix`, `test`, `docs`, `refactor`, `chore`).

## Reglas de seguridad (obligatorias)

- Toda tabla con datos de usuario tiene **RLS activado** y políticas por `auth.uid()`. Sin excepciones.
- La `service_role` key **nunca** va en el frontend ni en el repo.
- No leer ni modificar `.env`; usar `.env.example` como referencia.
- Validar en el cliente con Zod **y** en la BD con `check constraints`.
- No registrar montos ni descripciones de movimientos en logs o consola.
- Cambios de esquema solo mediante migraciones en `supabase/migrations/`. Los datos que deben existir en producción (ej. categorías predefinidas) van en migraciones, no en `seed.sql`.
- Las políticas de `update` siempre llevan `using` **y** `with check`; las de `insert`/`update` que referencian otra tabla verifican que la fila referenciada sea visible para el usuario (las FK no pasan por RLS).
- Funciones `security definer` solo si son imprescindibles, con `set search_path = ''`.
- La `service_role` key solo puede existir como variable de entorno de una Edge Function gestionada por Supabase.
- `seed.sql` y los tests usan solo datos ficticios, nunca datos reales de personas.

## Agentes

### Jerarquía

Usuario (dueño del producto, aprueba fases y pushes) → `orquestador` (coordina, verifica y reporta) → `dba`, `frontend`, `qa` y `revisor-seguridad` (ejecutan).

| Agente | Usar para |
|---|---|
| `orquestador` | Coordina tareas de tasks.md, delega, verifica, marca avances y reporta al usuario |
| `dba` | Esquema, migraciones, RLS, índices, seed, tipos generados |
| `frontend` | Componentes React, formularios, hooks, gráficos, estilos |
| `qa` | Tests unitarios, de RLS y e2e; ejecutar la suite y reportar fallas |
| `revisor-seguridad` | Revisión de solo lectura al cierre de cada fase |

Para búsquedas en el código usa el subagente integrado `Explore`.

## Definición de "terminado"

Una tarea está terminada cuando: cumple los criterios de aceptación de la spec, `npm run lint`, `npm run typecheck` y `npm run test` pasan, y está marcada en `tasks.md`.
