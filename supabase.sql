-- DREAM HOUSE | Supabase production setup
-- Primary administrator: dam572877@gmail.com
-- Safe to re-run; does not delete property/client rows.
create table if not exists public.dh_properties (
 id text primary key, data jsonb not null default '{}'::jsonb,
 updated_at timestamptz not null default now()
);
create table if not exists public.dh_clients (
 id text primary key, data jsonb not null default '{}'::jsonb,
 updated_at timestamptz not null default now()
);
grant usage on schema public to authenticated;
grant select,insert,update,delete on public.dh_properties,public.dh_clients to authenticated;
alter table public.dh_properties enable row level security;
alter table public.dh_clients enable row level security;
drop policy if exists "dh_properties_authenticated_access" on public.dh_properties;
drop policy if exists "dh_clients_authenticated_access" on public.dh_clients;
drop policy if exists "dh_properties_read_signed_in" on public.dh_properties;
drop policy if exists "dh_properties_insert_signed_in" on public.dh_properties;
drop policy if exists "dh_properties_update_signed_in" on public.dh_properties;
drop policy if exists "dh_properties_delete_admin_only" on public.dh_properties;
drop policy if exists "dh_clients_read_signed_in" on public.dh_clients;
drop policy if exists "dh_clients_insert_signed_in" on public.dh_clients;
drop policy if exists "dh_clients_update_signed_in" on public.dh_clients;
drop policy if exists "dh_clients_delete_admin_only" on public.dh_clients;
create policy "dh_properties_read_signed_in" on public.dh_properties for select to authenticated using (true);
create policy "dh_properties_insert_signed_in" on public.dh_properties for insert to authenticated with check (true);
create policy "dh_properties_update_signed_in" on public.dh_properties for update to authenticated using (true) with check (true);
create policy "dh_properties_delete_admin_only" on public.dh_properties for delete to authenticated using (lower(coalesce(auth.jwt()->>'email',''))='dam572877@gmail.com');
create policy "dh_clients_read_signed_in" on public.dh_clients for select to authenticated using (true);
create policy "dh_clients_insert_signed_in" on public.dh_clients for insert to authenticated with check (true);
create policy "dh_clients_update_signed_in" on public.dh_clients for update to authenticated using (true) with check (true);
create policy "dh_clients_delete_admin_only" on public.dh_clients for delete to authenticated using (lower(coalesce(auth.jwt()->>'email',''))='dam572877@gmail.com');
create or replace function public.dh_set_updated_at() returns trigger language plpgsql as $$
begin new.updated_at=now(); return new; end; $$;
drop trigger if exists dh_properties_updated_at on public.dh_properties;
create trigger dh_properties_updated_at before update on public.dh_properties for each row execute function public.dh_set_updated_at();
drop trigger if exists dh_clients_updated_at on public.dh_clients;
create trigger dh_clients_updated_at before update on public.dh_clients for each row execute function public.dh_set_updated_at();
insert into storage.buckets(id,name,public) values('dh-property-images','dh-property-images',true) on conflict(id) do update set public=true;
drop policy if exists "dh_property_images_public_read" on storage.objects;
drop policy if exists "dh_property_images_auth_insert" on storage.objects;
drop policy if exists "dh_property_images_auth_update" on storage.objects;
drop policy if exists "dh_property_images_auth_delete" on storage.objects;
create policy "dh_property_images_public_read" on storage.objects for select using(bucket_id='dh-property-images');
create policy "dh_property_images_auth_insert" on storage.objects for insert to authenticated with check(bucket_id='dh-property-images');
create policy "dh_property_images_auth_update" on storage.objects for update to authenticated using(bucket_id='dh-property-images') with check(bucket_id='dh-property-images');
create policy "dh_property_images_auth_delete" on storage.objects for delete to authenticated using(bucket_id='dh-property-images' and lower(coalesce(auth.jwt()->>'email',''))='dam572877@gmail.com');
notify pgrst,'reload schema';
