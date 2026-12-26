-- Chạy một lần trong Supabase > SQL Editor
create table public.staff (user_id uuid primary key references auth.users on delete cascade);
alter table public.staff enable row level security;
create function public.is_staff() returns boolean language sql security definer set search_path = ''
as $$ select exists(select 1 from public.staff where user_id = auth.uid()) $$;

create table public.customers (id text primary key, data jsonb not null, rev int not null default 1);
create table public.settings (id text primary key, data jsonb not null);
alter table public.customers enable row level security;
alter table public.settings enable row level security;
revoke all on public.customers, public.settings, public.staff from anon;
grant select, insert, update, delete on public.customers, public.settings to authenticated;
create policy staff_only on public.customers for all to authenticated using (public.is_staff()) with check (public.is_staff());
create policy staff_only on public.settings for all to authenticated using (public.is_staff()) with check (public.is_staff());

insert into storage.buckets (id, name, public) values ('photos', 'photos', false);
create policy staff_photos on storage.objects for all to authenticated
using (bucket_id = 'photos' and public.is_staff()) with check (bucket_id = 'photos' and public.is_staff());

-- Sau khi tạo tài khoản ở Authentication > Users, đổi email rồi chạy dòng này (bỏ hai dấu -- ở đầu):
-- insert into public.staff select id from auth.users where email = 'email-cua-ban@example.com';
