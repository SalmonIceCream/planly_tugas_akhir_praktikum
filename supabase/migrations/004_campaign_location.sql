-- Lokasi opsional untuk campaign (event offline / produksi konten).
alter table public.campaigns
  add column if not exists location_name text,
  add column if not exists latitude double precision,
  add column if not exists longitude double precision;

-- Koordinat harus berpasangan dan valid.
alter table public.campaigns
  add constraint campaigns_location_valid check (
    (latitude is null and longitude is null)
    or (latitude between -90 and 90 and longitude between -180 and 180)
  );