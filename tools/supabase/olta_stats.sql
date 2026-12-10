-- Olta: oyuncu istatistikleri (docs/istatistik.md; Kazı'nın tools/supabase/stats.sql'inin Olta'ya uyarlanmışı). Kazı'nın
-- Supabase projesinde (kazi, Frankfurt; Ersin'in seçimi 9 Aralık 2026) SQL Editor'de bir kez çalıştırılır; yeniden
-- çalıştırmak güvenlidir (tablo ve veriler kalır, işlev ve görünümler yenilenir). Kazı'nın tablosuna, işlevine ve
-- görünümlerine dokunmaz: Olta'nın her şeyi olta_ önekiyle.
--
-- Her oyuncu tek satır (olta_players): oyunun ürettiği rastgele oyuncu numarası (isim, e-posta, reklam kimliği yok),
-- açılış sayısı, toplam oyun süresi, izlenen reklamlar, ilerleme (rütbe, para, tutulan balık, defterdeki türler, bölge
-- canavarları, Gölün Sırrı, göl sevgisi, istekler, bırakılanlar, göl, teknikler, gidilen bölgeler, balıkçı), satın
-- alımlar. Oyun yalnızca report_olta işlevini çağırır; tabloyu dışarıdan kimse okuyamaz, yazamaz (RLS açık, kural yok).
-- Ersin tabloyu Table Editor'de ya da Türkçe sütunlu reports.olta_oyuncular görünümünde görür.

create table if not exists public.olta_players (
  id uuid primary key,
  first_seen timestamptz not null default now(),
  last_seen timestamptz not null default now(),
  platform text not null default '',
  app_version text not null default '',
  locale text not null default '',
  debug boolean not null default false,
  sessions integer not null default 0,
  play_seconds integer not null default 0,
  ads_rewarded integer not null default 0,
  ads_interstitial integer not null default 0,
  rank integer not null default 0,
  coins integer not null default 0,
  catches integer not null default 0,
  species integer not null default 0,
  ice_species integer not null default 0,
  bosses integer not null default 0,
  ice_boss boolean not null default false,
  letters integer not null default 0,
  map_pieces integer not null default 0,
  dough boolean not null default false,
  keeper boolean not null default false,
  ending boolean not null default false,
  love integer not null default 0,
  requests integer not null default 0,
  released integer not null default 0,
  lake text not null default '',
  technique text not null default '',
  techniques text[] not null default '{}',
  zones text[] not null default '{}',
  angler text not null default '',
  purchases text[] not null default '{}',
  reports integer not null default 0
);

-- Rapora yeni bir alan eklenince sütun burada da eklenir (create table if not exists var olan tabloyu değiştirmez):
--   alter table public.olta_players add column if not exists <ad> <tür> not null default <değer>;
-- Görünüme yeni sütun yalnızca sona eklenir (create or replace view sütunların yerini değiştiremez).
-- Satın alımlar oyunun iç adlarıyla gelir (StoreRules.PRODUCTS: "supporter"), mağaza kimliğiyle değil.

alter table public.olta_players enable row level security;
revoke all on table public.olta_players from anon, authenticated;

-- Dizi (jsonb) → kısa yazılardan dizi; dizi değilse boş. En fazla 16 öğe, her biri en fazla 40 harf.
create or replace function public.olta_text_list(j jsonb) returns text[]
language sql immutable set search_path = public as $$
  select case when jsonb_typeof(j) = 'array' then
    coalesce((select array_agg(left(v, 40)) from (
      select value as v from jsonb_array_elements_text(j) limit 16) s), '{}')
  else '{}'::text[] end
$$;

-- Sayı (jsonb) → 0..en_cok arası tam sayı; sayı değilse 0.
create or replace function public.olta_int(j jsonb, most integer) returns integer
language sql immutable set search_path = public as $$
  select case when jsonb_typeof(j) = 'number' then least(greatest(floor((j #>> '{}')::numeric), 0), most)::int else 0 end
$$;

-- Evet/hayır (jsonb) → boolean; değilse false.
create or replace function public.olta_bool(j jsonb) returns boolean
language sql immutable set search_path = public as $$
  select coalesce(jsonb_typeof(j) = 'boolean' and (j #>> '{}')::boolean, false)
$$;

-- Oyunun raporu: satır yoksa açılır, varsa güncellenir. Sayaçlar ve ilerleme yalnızca büyür (geç gelen eski rapor
-- küçültmez; para hariç: harcanınca azalır); göl, teknik, sürüm ve listeler son rapordaki gibi olur; bir kez olan
-- (Bekçi, bitiş, altın hamur, Ak Sakal) geri dönmez. Bozuk rapor sessizce atlanır.
create or replace function public.report_olta(p jsonb) returns void
language plpgsql security definer set search_path = public as $$
declare
  pid uuid;
begin
  if jsonb_typeof(p) <> 'object' then
    return;
  end if;
  begin
    pid := (p ->> 'id')::uuid;
  exception when others then
    return;
  end;
  if pid is null then
    return;
  end if;
  insert into public.olta_players as t (id, platform, app_version, locale, debug, sessions, play_seconds,
      ads_rewarded, ads_interstitial, rank, coins, catches, species, ice_species, bosses, ice_boss, letters,
      map_pieces, dough, keeper, ending, love, requests, released, lake, technique, techniques, zones, angler,
      purchases, reports)
  values (pid,
      left(coalesce(p ->> 'platform', ''), 20),
      left(coalesce(p ->> 'version', ''), 20),
      left(coalesce(p ->> 'locale', ''), 10),
      olta_bool(p -> 'debug'),
      olta_int(p -> 'sessions', 1000000),
      olta_int(p -> 'play_seconds', 100000000),
      olta_int(p -> 'ads_rewarded', 1000000),
      olta_int(p -> 'ads_interstitial', 1000000),
      olta_int(p -> 'rank', 100),
      olta_int(p -> 'coins', 100000000),
      olta_int(p -> 'catches', 10000000),
      olta_int(p -> 'species', 100),
      olta_int(p -> 'ice_species', 100),
      olta_int(p -> 'bosses', 20),
      olta_bool(p -> 'ice_boss'),
      olta_int(p -> 'letters', 20),
      olta_int(p -> 'map_pieces', 20),
      olta_bool(p -> 'dough'),
      olta_bool(p -> 'keeper'),
      olta_bool(p -> 'ending'),
      olta_int(p -> 'love', 100),
      olta_int(p -> 'requests', 1000000),
      olta_int(p -> 'released', 10000000),
      left(coalesce(p ->> 'lake', ''), 40),
      left(coalesce(p ->> 'technique', ''), 20),
      olta_text_list(p -> 'techniques'),
      olta_text_list(p -> 'zones'),
      left(coalesce(p ->> 'character', ''), 20),
      olta_text_list(p -> 'purchases'),
      1)
  on conflict (id) do update set
    last_seen = now(),
    platform = excluded.platform,
    app_version = excluded.app_version,
    locale = excluded.locale,
    debug = excluded.debug,
    sessions = greatest(t.sessions, excluded.sessions),
    play_seconds = greatest(t.play_seconds, excluded.play_seconds),
    ads_rewarded = greatest(t.ads_rewarded, excluded.ads_rewarded),
    ads_interstitial = greatest(t.ads_interstitial, excluded.ads_interstitial),
    rank = greatest(t.rank, excluded.rank),
    coins = excluded.coins,
    catches = greatest(t.catches, excluded.catches),
    species = greatest(t.species, excluded.species),
    ice_species = greatest(t.ice_species, excluded.ice_species),
    bosses = greatest(t.bosses, excluded.bosses),
    ice_boss = t.ice_boss or excluded.ice_boss,
    letters = greatest(t.letters, excluded.letters),
    map_pieces = greatest(t.map_pieces, excluded.map_pieces),
    dough = t.dough or excluded.dough,
    keeper = t.keeper or excluded.keeper,
    ending = t.ending or excluded.ending,
    love = greatest(t.love, excluded.love),
    requests = greatest(t.requests, excluded.requests),
    released = greatest(t.released, excluded.released),
    lake = excluded.lake,
    technique = excluded.technique,
    techniques = excluded.techniques,
    zones = excluded.zones,
    angler = excluded.angler,
    purchases = excluded.purchases,
    reports = t.reports + 1;
end
$$;

revoke all on function public.report_olta(jsonb) from public;
grant execute on function public.report_olta(jsonb) to anon, authenticated;
revoke all on function public.olta_text_list(jsonb) from public, anon, authenticated;
revoke all on function public.olta_int(jsonb, integer) from public, anon, authenticated;
revoke all on function public.olta_bool(jsonb) from public, anon, authenticated;

-- Ersin için Türkçe görünümler (reports şeması: oyunun API'sine açık değil; Kazı'nın görünümleri de orada). Table
-- Editor'de şema "reports", görünümler olta_oyuncular ve olta_ozet.
create schema if not exists reports;
revoke all on schema reports from public, anon, authenticated;

create or replace view reports.olta_oyuncular as
select
  id as oyuncu,
  first_seen as ilk_acilis,
  last_seen as son_gorulme,
  platform,
  app_version as surum,
  sessions as acilis,
  round(play_seconds / 60.0, 1) as dakika,
  ads_rewarded as odullu_reklam,
  ads_interstitial as gecis_reklami,
  ads_rewarded + ads_interstitial as toplam_reklam,
  rank as rutbe,
  coins as para,
  catches as tutulan,
  species as tur,
  ice_species as buz_tur,
  bosses as canavar,
  ice_boss as ak_sakal,
  letters as mektup,
  map_pieces as harita_parcasi,
  dough as altin_hamur,
  keeper as bekci,
  ending as bitis,
  love as gol_sevgisi,
  requests as istek,
  released as birakilan,
  lake as gol,
  technique as teknik,
  techniques as teknikler,
  zones as bolgeler,
  angler as balikci,
  'supporter' = any (purchases) as destekci,
  locale as dil,
  debug as deneme
from public.olta_players
order by last_seen desc;

create or replace view reports.olta_ozet as
select
  count(*) as oyuncu,
  count(*) filter (where last_seen > now() - interval '1 day') as son_24_saat,
  count(*) filter (where last_seen > now() - interval '7 days') as son_7_gun,
  round(avg(play_seconds) / 60.0, 1) as ortalama_dakika,
  round(avg(rank), 1) as ortalama_rutbe,
  sum(ads_rewarded) as odullu_reklam,
  sum(ads_interstitial) as gecis_reklami,
  count(*) filter (where 'supporter' = any (purchases)) as destekci,
  count(*) filter (where ice_species > 0) as buz_golune_giren,
  count(*) filter (where bosses >= 6) as alti_canavar,
  count(*) filter (where keeper) as bekciyi_tutan,
  count(*) filter (where platform = 'Android') as android,
  count(*) filter (where platform = 'iOS') as iphone
from public.olta_players
where not debug;

revoke all on all tables in schema reports from public, anon, authenticated;

-- Gizlilik politikasının sözü (4a): 24 ay hiç açılmayan oyuncunun satırı silinir. Supabase'de pg_cron eklentisiyle her
-- gece (Kazı'nın işi zaten açtı); eklenti yoksa yalnızca not düşer: Integrations → Cron'dan açılıp dosya yeniden
-- çalıştırılır.
do $do$
begin
  create extension if not exists pg_cron;
  perform cron.schedule('olta-eski-oyuncular', '27 3 * * *',
    $job$delete from public.olta_players where last_seen < now() - interval '24 months'$job$);
exception when others then
  raise notice 'pg_cron yok: eski oyuncuları silen günlük iş kurulmadı (docs/istatistik.md)';
end
$do$;
