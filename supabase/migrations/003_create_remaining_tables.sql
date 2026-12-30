begin;

-- ==========================================
-- 1. ACTIVITY LOGS
-- ==========================================

create table public.activity_logs (
    user_id uuid not null
        references public.profiles(id) on delete cascade,

    record_date date not null,

    steps integer check (steps >= 0),
    distance_km numeric(8,3) check (distance_km >= 0),
    average_heart_rate_bpm integer
        check (average_heart_rate_bpm > 0),

    source text not null
        check (source in ('manual', 'device')),

    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),

    primary key (user_id, record_date),

    check (
        num_nonnulls(
            steps, distance_km, average_heart_rate_bpm
        ) > 0
    )
);


-- ==========================================
-- 2. NEARBY FACILITIES
-- ==========================================

create table public.facilities (
    id uuid primary key default gen_random_uuid(),

    name text not null,

    category text not null
        check (category in ('Parks', 'Gyms', 'Clinics')),

    address text not null,
    description text,

    latitude double precision not null
        check (latitude between -90 and 90),

    longitude double precision not null
        check (longitude between -180 and 180),

    source_url text,
    verified_at timestamptz,
    is_active boolean not null default false,

    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),

    check (not is_active or verified_at is not null)
);


-- ==========================================
-- 3. REMINDERS
-- ==========================================

create table public.reminders (
    user_id uuid primary key
        references public.profiles(id) on delete cascade,

    water_enabled boolean not null default false,
    meal_enabled boolean not null default false,
    movement_enabled boolean not null default false,

    quiet_hours_start time not null default '22:00',
    quiet_hours_end time not null default '07:00',

    time_zone text not null,

    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now()
);


-- ==========================================
-- 4. CYCLE TRACKING
-- ==========================================

alter table public.profiles
add column cycle_tracking_enabled
boolean not null default false;

grant update (cycle_tracking_enabled)
on public.profiles to authenticated;

create table public.cycle_logs (
    id uuid primary key,

    user_id uuid not null
        references public.profiles(id) on delete cascade,

    period_start date not null,

    flow text not null default 'Not specified'
        check (
            flow in (
                'Light', 'Medium', 'Heavy',
                'Not specified'
            )
        ),

    symptoms text not null default 'None selected',

    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),

    unique (user_id, period_start)
);


-- ==========================================
-- 5. ADMINISTRATOR ROLES
-- ==========================================

create table public.admin_roles (
    user_id uuid primary key
        references public.profiles(id) on delete cascade,

    role text not null default 'admin'
        check (role = 'admin'),

    created_at timestamptz not null default now()
);


-- ==========================================
-- 6. ENABLE ROW LEVEL SECURITY
-- ==========================================

alter table public.activity_logs
enable row level security;

alter table public.facilities
enable row level security;

alter table public.reminders
enable row level security;

alter table public.cycle_logs
enable row level security;

alter table public.admin_roles
enable row level security;


-- ==========================================
-- 7. DATABASE PERMISSIONS
-- ==========================================

revoke all on public.activity_logs,
public.facilities,
public.reminders,
public.cycle_logs,
public.admin_roles
from public, anon, authenticated;

grant select on public.activity_logs,
public.facilities,
public.reminders,
public.cycle_logs,
public.admin_roles
to authenticated;

grant insert (
    user_id, record_date, steps,
    distance_km, average_heart_rate_bpm, source
) on public.activity_logs to authenticated;

grant update (
    user_id, record_date, steps,
    distance_km, average_heart_rate_bpm, source
) on public.activity_logs to authenticated;

grant insert (
    user_id, water_enabled, meal_enabled,
    movement_enabled, quiet_hours_start,
    quiet_hours_end, time_zone
) on public.reminders to authenticated;

grant update (
    user_id, water_enabled, meal_enabled,
    movement_enabled, quiet_hours_start,
    quiet_hours_end, time_zone
) on public.reminders to authenticated;

grant insert (
    id, user_id, period_start, flow, symptoms
) on public.cycle_logs to authenticated;

grant update (
    period_start, flow, symptoms
) on public.cycle_logs to authenticated;

grant insert (
    name, category, address, description,
    latitude, longitude, source_url,
    verified_at, is_active
) on public.facilities to authenticated;

grant update (
    name, category, address, description,
    latitude, longitude, source_url,
    verified_at, is_active
) on public.facilities to authenticated;

grant delete on public.activity_logs,
public.cycle_logs,
public.facilities
to authenticated;


-- ==========================================
-- 8. USER DATA SECURITY POLICIES
-- ==========================================

create policy "Users manage own activity logs"
on public.activity_logs
for all
to authenticated
using ((select auth.uid()) = user_id)
with check ((select auth.uid()) = user_id);

create policy "Users manage own reminders"
on public.reminders
for all
to authenticated
using ((select auth.uid()) = user_id)
with check ((select auth.uid()) = user_id);

create policy "Users view own cycle records"
on public.cycle_logs
for select
to authenticated
using ((select auth.uid()) = user_id);

create policy "Users delete own cycle records"
on public.cycle_logs
for delete
to authenticated
using ((select auth.uid()) = user_id);

create policy "Opted-in users insert own cycle records"
on public.cycle_logs
for insert
to authenticated
with check (
    (select auth.uid()) = user_id
    and exists (
        select 1 from public.profiles p
        where p.id = (select auth.uid())
        and p.cycle_tracking_enabled = true
    )
);

create policy "Opted-in users update own cycle records"
on public.cycle_logs
for update
to authenticated
using ((select auth.uid()) = user_id)
with check (
    (select auth.uid()) = user_id
    and exists (
        select 1 from public.profiles p
        where p.id = (select auth.uid())
        and p.cycle_tracking_enabled = true
    )
);


-- ==========================================
-- 9. ADMINISTRATOR SECURITY
-- ==========================================

create policy "Users view own administrator role"
on public.admin_roles
for select
to authenticated
using ((select auth.uid()) = user_id);

-- Regular users can only view active facilities
create policy "Users view active facilities"
on public.facilities
for select
to authenticated
using (is_active = true);

-- Administrators can view and manage all facilities
create policy "Admins manage facilities"
on public.facilities
for all
to authenticated
using (
    exists (
        select 1
        from public.admin_roles ar
        where ar.user_id = (select auth.uid())
        and ar.role = 'admin'
    )
)
with check (
    exists (
        select 1
        from public.admin_roles ar
        where ar.user_id = (select auth.uid())
        and ar.role = 'admin'
    )
);


-- ==========================================
-- 10. AUTOMATIC TIMESTAMP UPDATES
-- ==========================================

create trigger on_activity_updated
before update on public.activity_logs
for each row
execute function
bluewell_private.update_profile_timestamp();

create trigger on_facility_updated
before update on public.facilities
for each row
execute function
bluewell_private.update_profile_timestamp();

create trigger on_reminder_updated
before update on public.reminders
for each row
execute function
bluewell_private.update_profile_timestamp();

create trigger on_cycle_updated
before update on public.cycle_logs
for each row
execute function
bluewell_private.update_profile_timestamp();

commit;