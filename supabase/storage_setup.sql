-- Run this in Supabase Dashboard > SQL Editor.
-- The bucket serves public catalog/profile image URLs used by Image.network.
-- These write policies intentionally match the currently public Firebase rules:
-- any client with the publishable key can upload or delete files in this bucket.

insert into storage.buckets (
  id,
  name,
  public,
  file_size_limit,
  allowed_mime_types
)
values (
  'foodies-images',
  'foodies-images',
  true,
  52428800,
  array[
    'image/jpeg',
    'image/png',
    'image/webp',
    'image/heic',
    'image/heif'
  ]
)
on conflict (id) do update set
  public = excluded.public,
  file_size_limit = excluded.file_size_limit,
  allowed_mime_types = excluded.allowed_mime_types;

drop policy if exists "Foodies images are publicly readable" on storage.objects;
create policy "Foodies images are publicly readable"
on storage.objects
for select
using (bucket_id = 'foodies-images');

drop policy if exists "Anyone can upload Foodies images" on storage.objects;
create policy "Anyone can upload Foodies images"
on storage.objects
for insert
to anon, authenticated
with check (bucket_id = 'foodies-images');

drop policy if exists "Anyone can delete Foodies images" on storage.objects;
create policy "Anyone can delete Foodies images"
on storage.objects
for delete
to anon, authenticated
using (bucket_id = 'foodies-images');
