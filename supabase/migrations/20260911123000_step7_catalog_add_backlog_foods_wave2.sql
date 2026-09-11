with products(display_name, normalized_name, category_key, popularity_score) as (
  values
    ('Acqua di cocco', 'acqua di cocco', 'bevande', 48),
    ('Petto d''oca', 'petto d’oca', 'carne', 32),
    ('Cetrioli', 'cetrioli', 'verdura', 52),
    ('Pane grattato', 'pane grattato', 'forno', 49),
    ('Cavolo', 'cavolo', 'verdura', 48),
    ('Speck', 'speck', 'affettati', 52),
    ('Cioccolatini', 'cioccolatini', 'dolci', 46),
    ('Patatine', 'patatine', 'dispensa', 54),
    ('Piadina', 'piadina', 'forno', 50),
    ('Roastbeef', 'roastbeef', 'carne', 43),
    ('Radicchio rosso', 'radicchio rosso', 'verdura', 45),
    ('Lievito', 'lievito', 'forno', 52),
    ('Tè', 'te', 'caffe_te_infusi', 58),
    ('Spiedini misti', 'spiedini misti', 'carne', 44),
    ('Taralli', 'taralli', 'forno', 49),
    ('Fegatini di pollo', 'fegatini di pollo', 'carne', 37)
)
insert into public.products_catalog (
  display_name,
  normalized_name,
  category_id,
  popularity_score
)
select
  p.display_name,
  p.normalized_name,
  c.id,
  p.popularity_score
from products p
join public.categories c on c.key = p.category_key
on conflict (normalized_name) do update
set
  display_name = excluded.display_name,
  category_id = excluded.category_id,
  popularity_score = greatest(public.products_catalog.popularity_score, excluded.popularity_score);

with nutrition_facts (
  normalized_name,
  per_unit,
  energy_kcal,
  carbohydrates_g,
  sugars_g,
  proteins_g,
  fats_g,
  saturated_fats_g,
  salt_g
) as (
  values
    ('acqua di cocco', 'ml', 19, 3.7, 2.6, 0.7, 0.2, 0.2, 0.26),
    ('petto d’oca', 'g', 161, 0.0, 0.0, 23.0, 7.0, 2.3, 0.18),
    ('cetrioli', 'g', 15, 3.6, 1.7, 0.7, 0.1, 0.0, 0.01),
    ('pane grattato', 'g', 395, 72.0, 6.0, 13.0, 5.3, 1.2, 1.8),
    ('cavolo', 'g', 25, 5.8, 3.2, 1.3, 0.1, 0.0, 0.05),
    ('speck', 'g', 300, 0.5, 0.5, 30.0, 20.0, 7.0, 4.5),
    ('cioccolatini', 'g', 535, 59.0, 52.0, 6.0, 31.0, 19.0, 0.15),
    ('patatine', 'g', 536, 53.0, 0.5, 6.5, 34.0, 3.0, 1.3),
    ('piadina', 'g', 340, 52.0, 2.0, 8.0, 11.0, 4.5, 1.7),
    ('roastbeef', 'g', 170, 0.0, 0.0, 27.0, 7.0, 2.6, 0.2),
    ('radicchio rosso', 'g', 23, 4.5, 0.6, 1.4, 0.3, 0.1, 0.06),
    ('lievito', 'g', 105, 12.0, 0.0, 8.4, 1.9, 0.3, 0.13),
    ('te', 'ml', 1, 0.3, 0.0, 0.0, 0.0, 0.0, 0.01),
    ('spiedini misti', 'g', 220, 1.0, 0.5, 22.0, 14.0, 5.0, 0.7),
    ('taralli', 'g', 440, 66.0, 2.5, 10.0, 15.0, 2.5, 2.0),
    ('fegatini di pollo', 'g', 119, 0.7, 0.0, 17.0, 4.8, 1.6, 0.18)
)
insert into public.product_nutrition_facts (
  product_id,
  per_quantity,
  per_unit,
  energy_kcal,
  carbohydrates_g,
  sugars_g,
  proteins_g,
  fats_g,
  saturated_fats_g,
  salt_g,
  source,
  updated_at
)
select
  pc.id,
  100,
  nf.per_unit,
  nf.energy_kcal,
  nf.carbohydrates_g,
  nf.sugars_g,
  nf.proteins_g,
  nf.fats_g,
  nf.saturated_fats_g,
  nf.salt_g,
  'generic',
  now()
from nutrition_facts nf
join public.products_catalog pc on pc.normalized_name = nf.normalized_name
on conflict (product_id) do update
set
  per_quantity = excluded.per_quantity,
  per_unit = excluded.per_unit,
  energy_kcal = excluded.energy_kcal,
  carbohydrates_g = excluded.carbohydrates_g,
  sugars_g = excluded.sugars_g,
  proteins_g = excluded.proteins_g,
  fats_g = excluded.fats_g,
  saturated_fats_g = excluded.saturated_fats_g,
  salt_g = excluded.salt_g,
  source = excluded.source,
  updated_at = now();

with nickel_levels(normalized_name, nickel_level) as (
  values
    ('acqua di cocco', 'MEDIUM'),
    ('petto d’oca', 'LOW'),
    ('cetrioli', 'MEDIUM'),
    ('pane grattato', 'MEDIUM'),
    ('cavolo', 'MEDIUM'),
    ('speck', 'LOW'),
    ('cioccolatini', 'HIGH'),
    ('patatine', 'MEDIUM'),
    ('piadina', 'MEDIUM'),
    ('roastbeef', 'LOW'),
    ('radicchio rosso', 'MEDIUM'),
    ('lievito', 'MEDIUM'),
    ('te', 'HIGH'),
    ('spiedini misti', 'LOW'),
    ('taralli', 'MEDIUM'),
    ('fegatini di pollo', 'LOW')
)
insert into public.product_nickel_levels (
  product_id,
  nickel_level,
  source,
  updated_at
)
select
  pc.id,
  nl.nickel_level,
  'generic',
  now()
from nickel_levels nl
join public.products_catalog pc on pc.normalized_name = nl.normalized_name
on conflict (product_id) do update
set
  nickel_level = excluded.nickel_level,
  source = excluded.source,
  updated_at = now();

select public.resolve_catalog_product_request(id)
from public.products_catalog
where normalized_name in (
  'acqua di cocco',
  'petto d’oca',
  'cetrioli',
  'pane grattato',
  'cavolo',
  'speck',
  'cioccolatini',
  'patatine',
  'piadina',
  'roastbeef',
  'radicchio rosso',
  'lievito',
  'te',
  'spiedini misti',
  'taralli',
  'fegatini di pollo'
);
