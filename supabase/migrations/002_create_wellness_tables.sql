begin;

-- ==========================================
-- 1. WELLNESS GOALS TABLE
-- ==========================================

create table public.goals (
    user_id uuid primary key
        references public.profiles(id) on delete cascade,

    water_goal_ml integer check (water_goal_ml > 0),
    calorie_goal_kcal integer check (calorie_goal_kcal > 0),
    step_goal integer check (step_goal > 0),

    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now()
);


-- ==========================================
-- 2. WATER LOGS TABLE
-- ==========================================

create table public.water_logs (
    id uuid primary key,

    user_id uuid not null
        references public.profiles(id) on delete cascade,

    amount_ml integer not null
        check (amount_ml between 1 and 10000),

    logged_at timestamptz not null,

    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now()
);


-- ==========================================
-- 3. MEAL LOGS TABLE
-- ==========================================

create table public.meal_logs (
    id uuid primary key,

    user_id uuid not null
        references public.profiles(id) on delete cascade,

    meal_name text not null
        check (char_length(trim(meal_name)) between 1 and 200),

    meal_type text not null
        check (char_length(trim(meal_type)) between 1 and 50),

    calories_kcal integer not null
        check (calories_kcal >= 0),

    notes text default '',
    photo_path text,

    logged_at timestamptz not null,

    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),

    check (
        photo_path is null
        or split_part(photo_path, '/', 1) = user_id::text
    )
);


-- ==========================================
-- 4. DATABASE INDEXES
-- ==========================================

create index water_logs_user_date_idx
on public.water_logs (user_id, logged_at desc);

create index meal_logs_user_date_idx
on public.meal_logs (user_id, logged_at desc);


-- ==========================================
-- 5. ENABLE ROW LEVEL SECURITY
-- ==========================================

alter table public.goals enable row level security;
alter table public.water_logs enable row level security;
alter table public.meal_logs enable row level security;


-- ==========================================
-- 6. DATABASE PERMISSIONS
-- ==========================================

revoke all on public.goals,
public.water_logs, public.meal_logs
from public, anon, authenticated;

grant select on public.goals,
public.water_logs, public.meal_logs
to authenticated;

grant insert (
    user_id,
    water_goal_ml,
    calorie_goal_kcal,
    step_goal
) on public.goals to authenticated;

grant update (
    user_id,
    water_goal_ml,
    calorie_goal_kcal,
    step_goal
) on public.goals to authenticated;

grant insert (
    id, user_id, amount_ml, logged_at
) on public.water_logs to authenticated;

grant update (
    amount_ml, logged_at
) on public.water_logs to authenticated;

grant insert (
    id, user_id, meal_name, meal_type,
    calories_kcal, notes, photo_path, logged_at
) on public.meal_logs to authenticated;

grant update (
    meal_name, meal_type, calories_kcal,
    notes, photo_path, logged_at
) on public.meal_logs to authenticated;

grant delete on public.water_logs,
public.meal_logs to authenticated;


-- ==========================================
-- 7. ROW LEVEL SECURITY POLICIES
-- ==========================================

create policy "Users manage own goals"
on public.goals
for all
to authenticated
using ((select auth.uid()) = user_id)
with check ((select auth.uid()) = user_id);

create policy "Users manage own water logs"
on public.water_logs
for all
to authenticated
using ((select auth.uid()) = user_id)
with check ((select auth.uid()) = user_id);

create policy "Users manage own meal logs"
on public.meal_logs
for all
to authenticated
using ((select auth.uid()) = user_id)
with check ((select auth.uid()) = user_id);


-- ==========================================
-- 8. AUTOMATIC TIMESTAMP UPDATES
-- ==========================================

create trigger on_goals_updated
before update on public.goals
for each row
execute function bluewell_private.update_profile_timestamp();

create trigger on_water_log_updated
before update on public.water_logs
for each row
execute function bluewell_private.update_profile_timestamp();

create trigger on_meal_log_updated
before update on public.meal_logs
for each row
execute function bluewell_private.update_profile_timestamp();

commit;