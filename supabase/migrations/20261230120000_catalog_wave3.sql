create temporary table wave3_products as
select * from (values
('Senape','condimenti',array[60,5.8,0.9,3.7,3.3,0.2,2.8]::numeric[]),
('Capperi','condimenti',array[23,4.9,0.4,2.4,0.9,0.2,5.9]::numeric[]),
('Jerky','carne',array[410,11,9,33,26,11,5.2]::numeric[]),
('Ostrica','pesce',array[68,3.9,0,7,2.5,0.8,0.5]::numeric[]),
('Guanciale','affettati',array[655,0,0,7,70,25,2.5]::numeric[]),
('Crema di cocco','dispensa',array[330,6.7,3,3.6,34.7,30.8,0.01]::numeric[]),
('Albume','dispensa',array[52,0.7,0.7,10.9,0.2,0,0.42]::numeric[]),
('Sgombro in scatola','pesce',array[205,0,0,24,12,3,1]::numeric[]),
('Scalogno','verdura',array[72,16.8,7.9,2.5,0.1,0,0.03]::numeric[]),
('Cheddar','latticini',array[403,1.3,0.5,25,33,21,1.6]::numeric[]),
('Faraona','carne',array[110,0,0,23,2,0.5,0.15]::numeric[]),
('Coniglio','carne',array[136,0,0,20,6,1.8,0.12]::numeric[]),
('Ossobuco','carne',array[154,0,0,20,8,3,0.15]::numeric[]),
('Scarola','verdura',array[17,3.4,0.3,1.3,0.2,0.05,0.06]::numeric[]),
('Tortellini','pasta_riso',array[290,43,2,12,8,3,1.6]::numeric[]),
('Alici sott’olio','pesce',array[210,0,0,29,10,2.2,9]::numeric[]),
('Brodo','dispensa',array[7,0.4,0.2,0.8,0.2,0.05,0.7]::numeric[]),
('Tovaglioli','igiene_casa',null),
('Fazzoletti','igiene_casa',null),
('Forme scarpe','igiene_casa',null)
) as v(label,k,n);

insert into public.products_catalog(display_name,normalized_name,category_id,popularity_score)
select w.label,lower(w.label),c.id,30 from wave3_products w join public.categories c on c.key=w.k
on conflict (normalized_name) do nothing;

insert into public.product_nutrition_facts(product_id,per_unit,energy_kcal,carbohydrates_g,sugars_g,proteins_g,fats_g,saturated_fats_g,salt_g,source)
select p.id,case when w.label='Brodo' then 'ml' else 'g' end,n[1],n[2],n[3],n[4],n[5],n[6],n[7],'generic_estimate'
from wave3_products w join public.products_catalog p on p.normalized_name=lower(w.label)
where n is not null on conflict (product_id) do nothing;

insert into public.product_nickel_levels(product_id,nickel_level,source)
select p.id,'UNKNOWN','unverified' from wave3_products w join public.products_catalog p on p.normalized_name=lower(w.label)
where n is not null on conflict (product_id) do nothing;

select public.resolve_catalog_product_request(p.id) from wave3_products w join public.products_catalog p on p.normalized_name=lower(w.label);
drop table pg_temp.wave3_products;

insert into public.product_aliases(product_id,alias_normalized)
select id,'prugne' from public.products_catalog where normalized_name='prugna'
and not exists (select 1 from public.product_aliases where alias_normalized='prugne');
update public.shopping_items s set product_id=p.id,category_id=p.category_id from public.products_catalog p
where p.normalized_name='prugna' and s.normalized_text='prugne' and s.product_id is null;
update public.catalog_product_requests r set added_product_id=p.id,status='ADDED' from public.products_catalog p
where p.normalized_name='prugna' and r.normalized_text='prugne' and r.status='OPEN';
