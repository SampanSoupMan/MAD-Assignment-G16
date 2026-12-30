begin;

-- Create the user profiles table
create table public.profiles (
    id uuid primary key
        references auth.users(id) on delete cascade,

    full_name text not null default 'Bluewell user',
    birth_date date,
    height_cm numeric(6,2),
    weight_kg numeric(6,2),
    gender_preference text default 'Not specified',
    activity_level text default 'Not specified',
    wellness_goal text default 'Not specified',
    health_notes text,

    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),

    check (char_length(trim(full_name)) between 1 and 120),
    check (height_cm > 0 and height_cm <= 1000),
    check (weight_kg > 0 and weight_kg <= 1000)
);

-- Enable Row Level Security
alter table public.profiles enable row level security;

-- Restrict database permissions
revoke all on public.profiles
from public, anon, authenticated;

grant select on public.profiles to authenticated;

grant update (
    full_name,
    birth_date,
    height_cm,
    weight_kg,
    gender_preference,
    activity_level,
    wellness_goal,
    health_notes
) on public.profiles to authenticated;

-- Users can only view their own profile
create policy "Users can view own profile"
on public.profiles
for select
to authenticated
using ((select auth.uid()) = id);

-- Users can only update their own profile
create policy "Users can update own profile"
on public.profiles
for update
to authenticated
using ((select auth.uid()) = id)
with check ((select auth.uid()) = id);

-- Create a private schema for backend functions
create schema if not exists bluewell_private;

revoke all on schema bluewell_private
from public, anon, authenticated;

-- Automatically create a profile upon registration
create function bluewell_private.create_profile()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
    insert into public.profiles (id, full_name)
    values (
        new.id,
        left(
            coalesce(
                nullif(trim(new.raw_user_meta_data ->> 'full_name'), ''),
                'Bluewell user'
            ),
            120
        )
    );

    return new;
end;
$$;

revoke all on function bluewell_private.create_profile()
from public, anon, authenticated;

-- Trigger the function after a new account is created
create trigger on_bluewell_user_created
after insert on auth.users
for each row
execute function bluewell_private.create_profile();

-- Automatically maintain the updated_at timestamp
create function bluewell_private.update_profile_timestamp()
returns trigger
language plpgsql
set search_path = ''
as $$
begin
    new.updated_at = now();
    return new;
end;
$$;

revoke all on function
bluewell_private.update_profile_timestamp()
from public, anon, authenticated;

create trigger on_profile_updated
before update on public.profiles
for each row
execute function bluewell_private.update_profile_timestamp();

commit;