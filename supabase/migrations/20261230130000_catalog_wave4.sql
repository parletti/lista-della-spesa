create temporary table wave4_products as
select * from (values
('Bicarbonato di sodio','dispensa',array[0,0,0,0,0,0,68.4]::numeric[],'bicarbonato'),
('Brioche','forno',array[390,50,17,7.2,18.3,9,0.8]::numeric[],'brioche varie'),
('Fettine per involtini','carne',array[130,0,0,22,4.7,1.8,0.13]::numeric[],null),
('Fuselli di pollo','carne',array[161,0,0,18,9.2,2.5,0.22]::numeric[],'fuselli o sottocoscia di pollo'),
('Sottocosce di pollo','carne',array[211,0,0,17,15.3,4.3,0.2]::numeric[],'sottocoscia di pollo'),
('Gelatina alimentare','dispensa',array[335,0,0,85.6,0.1,0,0.49]::numeric[],'gelatina'),
('Deodorante intimo','igiene_casa',null,null),
('Lamette','igiene_casa',null,null)
) as v(label,k,n,alias_name);

insert into public.products_catalog(display_name,normalized_name,category_id,popularity_score)
select w.label,lower(w.label),c.id,30 from wave4_products w join public.categories c on c.key=w.k
on conflict (normalized_name) do nothing;

insert into public.product_nutrition_facts(product_id,per_unit,energy_kcal,carbohydrates_g,sugars_g,proteins_g,fats_g,saturated_fats_g,salt_g,source)
select p.id,case when w.label='Brodo' then 'ml' else 'g' end,n[1],n[2],n[3],n[4],n[5],n[6],n[7],'generic_estimate'
from wave4_products w join public.products_catalog p on p.normalized_name=lower(w.label)
where n is not null on conflict (product_id) do nothing;

insert into public.product_nickel_levels(product_id,nickel_level,source)
select p.id,'UNKNOWN','unverified' from wave4_products w join public.products_catalog p on p.normalized_name=lower(w.label)
where n is not null on conflict (product_id) do nothing;

select public.resolve_catalog_product_request(p.id) from wave4_products w join public.products_catalog p on p.normalized_name=lower(w.label);

insert into public.product_aliases(product_id,alias_normalized)
select p.id,w.alias_name from wave4_products w join public.products_catalog p on p.normalized_name=lower(w.label)
where w.alias_name is not null and not exists (select 1 from public.product_aliases where alias_normalized=w.alias_name);

update public.shopping_items s set product_id=p.id,category_id=p.category_id,normalized_text=p.normalized_name
from wave4_products w join public.products_catalog p on p.normalized_name=lower(w.label)
where s.product_id is null and s.normalized_text=w.alias_name and w.label <> 'Sottocosce di pollo';
update public.catalog_product_requests r set added_product_id=p.id,status='ADDED'
from wave4_products w join public.products_catalog p on p.normalized_name=lower(w.label)
where r.status='OPEN' and r.normalized_text=w.alias_name and w.label <> 'Sottocosce di pollo';
drop table pg_temp.wave4_products;
