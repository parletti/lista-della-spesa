-- Punteggi per porzione e analogie documentati in docs/NICKEL.md
with ratings(name, level, reference_note) as (values
  ('senape', 'LOW', 'Rebelytics Global 2024-08 | 0 | senape pronta 5 g'),
  ('jerky', 'LOW', 'Rebelytics Global 2024-08 | 1 | ~manzo stagionato 30 g'),
  ('ostrica', 'HIGH', 'Rebelytics Global 2024-08 | 6 | ostrica cruda 125 g'),
  ('guanciale', 'LOW', 'Rebelytics Global 2024-08 | 1 | ~suino stagionato 30 g'),
  ('albume', 'LOW', 'Rebelytics Global 2024-08 | 1 | ~uovo intero 100 g'),
  ('sgombro in scatola', 'LOW', 'Rebelytics Global 2024-08 | 1 | ~pesce in scatola 55 g'),
  ('scalogno', 'LOW', 'Rebelytics Global 2024-08 | 1 | ~cipolla 85 g'),
  ('cheddar', 'LOW', 'Rebelytics Global 2024-08 | 1 | ~formaggio 30 g'),
  ('faraona', 'LOW', 'Rebelytics Global 2024-08 | 1 | ~pollame 125 g'),
  ('coniglio', 'LOW', 'Rebelytics Global 2024-08 | 1 | coniglio 125 g'),
  ('ossobuco', 'LOW', 'Rebelytics Global 2024-08 | 1 | ~vitello 125 g'),
  ('scarola', 'MEDIUM', 'Rebelytics Global 2024-08 | 3 | ~indivia e radicchio 85 g'),
  ('alici sott’olio', 'LOW', 'Rebelytics Global 2024-08 | 1 | ~pesce in conserva 55 g'),
  ('brodo', 'LOW', 'Rebelytics Global 2024-08 | 1 | brodo 250 g'),
  ('bicarbonato di sodio', 'LOW', 'Rebelytics Global 2024-08 | 0 | bicarbonato 0,6 g'),
  ('brioche', 'LOW', 'Rebelytics Global 2024-08 | 1 | ~pasticceria semplice 55 g'),
  ('fettine per involtini', 'LOW', 'Rebelytics Global 2024-08 | 1 | ~manzo 125 g'),
  ('fuselli di pollo', 'LOW', 'Rebelytics Global 2024-08 | 1 | ~pollame 125 g'),
  ('sottocosce di pollo', 'LOW', 'Rebelytics Global 2024-08 | 1 | ~pollame 125 g')
)
update public.product_nickel_levels n
set nickel_level = r.level, source = r.reference_note
from ratings r join public.products_catalog p on p.normalized_name = r.name
where n.product_id = p.id and n.nickel_level = 'UNKNOWN' and n.source = 'unverified';
