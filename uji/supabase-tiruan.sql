-- Tiruan skema storage Supabase untuk uji di PostgreSQL lokal. JANGAN dijalankan di Supabase.
-- Buat dulu: create role anon; create role authenticated;
create schema storage; create schema extensions;
create table storage.buckets(id text primary key,name text not null,public boolean default false,file_size_limit bigint,allowed_mime_types text[]);
create table storage.objects(id uuid default gen_random_uuid() primary key,bucket_id text,name text,version text,unique(bucket_id,name)); alter table storage.objects enable row level security;
grant usage on schema storage to anon; grant all on storage.objects to anon;
alter default privileges in schema public grant all on tables to anon,authenticated; alter default privileges in schema public grant all on functions to anon,authenticated;
