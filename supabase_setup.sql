-- Run in Supabase Dashboard > SQL Editor > New query
create table if not exists public.profiles (
 id uuid primary key references auth.users(id) on delete cascade,
 full_name text not null default '', faculty text not null default '',
 department text not null default '', level text not null default '',
 created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
alter table public.profiles enable row level security;
drop policy if exists "Students can view their own profile" on public.profiles;
create policy "Students can view their own profile" on public.profiles for select to authenticated using (auth.uid()=id);
drop policy if exists "Students can update their own profile" on public.profiles;
create policy "Students can update their own profile" on public.profiles for update to authenticated using (auth.uid()=id) with check (auth.uid()=id);
create or replace function public.handle_new_user() returns trigger language plpgsql security definer set search_path='' as $$
begin
 insert into public.profiles(id,full_name,faculty,department,level) values(new.id,coalesce(new.raw_user_meta_data->>'full_name',''),coalesce(new.raw_user_meta_data->>'faculty',''),coalesce(new.raw_user_meta_data->>'department',''),coalesce(new.raw_user_meta_data->>'level',''));
 return new;
end; $$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users for each row execute procedure public.handle_new_user();
