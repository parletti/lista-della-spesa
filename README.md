# Lista della Spesa

App web (Next.js + Supabase) per lista spesa condivisa famigliare con:
- accesso via email/password (membri esistenti)
- onboarding nuovi utenti via inviti monouso
- impostazione password obbligatoria dopo accettazione invito
- reset password via email
- segnalazione realtime "in spesa" (start/stop manuale con auto-scadenza 60 minuti)
- sincronizzazione realtime
- condivisione selettiva lista `Da comprare` (mobile/laptop) con export testuale per categoria
- autocomplete prodotti/categorie
- raggruppamento prodotti per categoria
- menu azioni item (`...`) con assegnazione categoria persistente
- rinomina condivisa del nome item da menu `...` (persistente su DB)
- valori nutrizionali generici da menu `...` (fallback se non disponibili)
- livello nichel informativo da suggerimenti e menu `...` (`Basso`/`Medio`/`Alto`/`Non disponibile`)
- backlog automatico prodotti mancanti dal catalogo (consultabile via Codex/SQL)
- UI iOS-like con palette soft e separazione visiva tra `Da comprare` e `Comprati`
- PWA installabile con supporto offline base

## Requisiti
- Node.js >= 20
- npm >= 10
- progetto Supabase attivo

## Setup rapido
1. Installa dipendenze:

```bash
npm install
```

2. Crea `.env.local` da `.env.example`:

```bash
cp .env.example .env.local
```

3. Compila variabili:

```env
NEXT_PUBLIC_SUPABASE_URL=...
NEXT_PUBLIC_SUPABASE_ANON_KEY=...
SUPABASE_SERVICE_ROLE_KEY=...
```

4. Configura Supabase Auth:
- `Authentication` -> `URL Configuration`
- `Site URL`: `http://127.0.0.1:3000`
- `Redirect URL`: `http://127.0.0.1:3000/auth/confirm`

5. Avvia in locale:

```bash
npm run dev -- --hostname 127.0.0.1 --port 3000
```

## Database migration (manuale via SQL Editor)
Esegui in ordine i file in `supabase/migrations/`:
1. `20260226173000_step2_base_schema_rls.sql`
2. `20260226180000_step4_shopping_items.sql`
3. `20260226191000_step6_invites.sql`
4. `20260226195000_step7_catalog_autocomplete.sql`
5. `20260226232051_step7_catalog_expand_foods.sql`
6. `20260227082223_step7_catalog_latticini_expand.sql`
7. `20260227083735_step7_catalog_latticini_formaggi_milk_type.sql`
8. `20260227084647_step7_catalog_frutta_expand.sql`
9. `20260227085735_step7_catalog_caffe_te_infusi.sql`
10. `20260227093030_step7_catalog_split_carne_pesce_affettati.sql`
11. `20260227103000_step7_catalog_pasta_riso.sql`
12. `20260227112000_step7_catalog_remove_generic_riso_from_dispensa.sql`
13. `20260227130000_step7_catalog_frutta_secca.sql`
14. `20260227134000_step7_catalog_dolci.sql`
15. `20260227135500_step7_catalog_add_funghi_to_verdura.sql`
16. `20260227141000_step7_catalog_legumi.sql`
17. `20260227143000_step7_catalog_add_salsa_di_soia_to_dispensa.sql`
18. `20260227150000_step7_catalog_condimenti.sql`
19. `20260228114000_step7_catalog_latticini_add_items.sql`
20. `20260228162000_step7_catalog_condimenti_add_olive.sql`
21. `20260301100500_step7_catalog_carne_add_fegato_vitello.sql`
22. `20260301103000_step5_shopping_presence_sessions.sql`
23. `20260302100000_step7_catalog_add_cocco_kefir_flours.sql`
24. `20260302102000_step7_catalog_add_flours_base.sql`
25. `20260302104000_step7_catalog_add_home_supplies.sql`
26. `20260303120000_step7_product_nutrition_facts.sql`
27. `20260303121000_step7_product_nutrition_facts_seed_wave1.sql`
28. `20260304100000_step7_product_nutrition_facts_seed_wave2.sql`
29. `20260304113000_step7_product_nutrition_facts_seed_wave3.sql`
30. `20260304123000_step7_product_nutrition_facts_seed_wave4_all_remaining_food.sql`
31. `20260310110000_step7_product_nickel_levels.sql`
32. `20260310111000_step7_product_nickel_levels_seed_v1.sql`
33. `20260319113000_step7_catalog_product_requests.sql`
34. `20260319120000_step7_catalog_add_formaggio_cremoso_tipo_philadelfia.sql`
35. `20260319123000_step7_catalog_remove_unused_carne_pesce.sql`
36. `20260511113000_step7_catalog_add_backlog_foods_wave1.sql`
37. `20260511120000_step7_catalog_add_backlog_non_foods_wave1.sql`
38. `20260911123000_step7_catalog_add_backlog_foods_wave2.sql`
39. `20261230120000_catalog_wave3.sql`
40. `20261230130000_catalog_wave4.sql`
41. `20261230140000_nickel_waves_3_4.sql` ([criteri e fonti](docs/NICKEL.md))

## Comandi utili
```bash
npm run lint
npm run typecheck
npm run build
```

Health check DB:
```bash
curl http://127.0.0.1:3000/api/health/db
```

Autocomplete test:
```bash
curl "http://127.0.0.1:3000/api/autocomplete?q=lat"
```

## PWA/Offline
- Manifest disponibile su `/manifest.webmanifest`
- Service worker: `public/sw.js`
- Pagina fallback offline: `/offline`
- Queue offline minima: aggiunta prodotti accodata e sincronizzata quando torna la connessione
- Nota: registrazione service worker temporaneamente disattivata in runtime per evitare cache stale durante debug UI.

## Flusso utente
1. Admin crea famiglia.
2. Utente esistente accede da `/login` con email/password.
3. Admin genera invito (valido 24h, monouso) per nuovi membri.
4. Nuovo utente apre link invito, effettua login via magic link e accetta invito.
5. Dopo accettazione invito, imposta password obbligatoriamente su `/login/reset`.
6. Membri aggiungono/spuntano prodotti in realtime.
7. Un membro può attivare `Sto facendo la spesa`; tutti vedono il banner realtime in dashboard.
8. Un membro può condividere all'esterno solo la lista `Da comprare`, selezionando i prodotti da includere.
9. Da menu `...`, i membri possono assegnare/modificare categoria e rinominare un item (persistente su DB item).
10. Da menu `...`, i membri possono aprire una scheda con valori nutrizionali generici per 100g/100ml quando disponibili.
11. Nei suggerimenti autocomplete e nel menu `...`, i membri vedono anche il livello nichel informativo del prodotto.
12. Se un prodotto viene aggiunto come testo libero e non esiste ancora nel catalogo, l'app registra automaticamente una richiesta backlog globale deduplicata.

## Sicurezza (attuale)
- Login principale con email/password.
- Password policy: minimo 10 caratteri, almeno maiuscola/minuscola/numero, blocco password deboli.
- Creazione nuovi utenti vincolata a invito.
- Token invito salvato hashato (mai in chiaro).
- RLS attiva sulle tabelle family-scoped.
- Rate-limit endpoint auth sensibili (`IP+token` e `IP+email`).
- `SUPABASE_SERVICE_ROLE_KEY` usata solo server-side.
- Sessione applicativa massima 30 giorni con logout forzato oltre soglia.

## Note operative recenti
- Callback auth robusta per diversi formati link Supabase (`code`, `token_hash`, hash token).
- Pagina `/auth/confirm` dedicata al completamento sessione.
- Service Worker temporaneamente disattivato per evitare UI stale da cache durante sviluppo/debug.
- Toggle `Comprato/Compra` ottimizzato lato UI con comportamento ottimistico (feedback immediato).
- Valori nutrizionali generici disponibili da menu item (`...`) con fallback `Valori nutrizionali non disponibili`.
- Livello nichel informativo disponibile su prodotti alimentari (`LOW|MEDIUM|HIGH|UNKNOWN`), mostrato in italiano in UI.
- I prodotti mancanti dal catalogo vengono registrati in `catalog_product_requests` con contatore richieste e ultimo testo visto.
- Recovery/reset password via link reso più robusto anche quando Supabase finalizza la sessione con un piccolo ritardo lato browser.
- Autocomplete UI attivato solo da 3 caratteri per ridurre chiamate e migliorare reattività.
- Suggerimenti autocomplete mostrati in lista estesa, ordinati per categoria e poi per prodotto.
- Suggerimenti prodotto con leggero rientro sotto la categoria per migliorare la leggibilità.
- Restyling cromatico dashboard:
  - pannelli `Da comprare`/`Comprati` differenziati con tonalità dedicate
  - categorie mostrate come badge visuali
  - item pending/bought con contrasto coerente e non aggressivo
  - pannello suggerimenti con header categoria evidenziati
- Tuning compatto layout:
  - font e controlli leggermente ridotti
  - spaziature ottimizzate per mostrare più contenuto
  - gerarchia cromatica mantenuta (pannelli e badge categoria)

## Documentazione completa
- Documento progetto (obiettivo, requisiti, flussi): [docs/PRODUCT_SPEC.md](docs/PRODUCT_SPEC.md)
- Architettura: [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)
- Sicurezza: [docs/SECURITY.md](docs/SECURITY.md)
- Stato implementazione: [docs/IMPLEMENTATION_STATUS.md](docs/IMPLEMENTATION_STATUS.md)
- Note migration Supabase: [supabase/README.md](supabase/README.md)

## Query backlog mancanti
Prodotti da catalogare ancora aperti:

```sql
select
  normalized_text,
  raw_text_last_seen,
  request_count,
  first_seen_at,
  last_seen_at
from public.catalog_product_requests
where status = 'OPEN'
order by request_count desc, last_seen_at desc;
```

## Deploy on Vercel

The easiest way to deploy your Next.js app is to use the [Vercel Platform](https://vercel.com/new?utm_medium=default-template&filter=next.js&utm_source=create-next-app&utm_campaign=create-next-app-readme) from the creators of Next.js.

Check out our [Next.js deployment documentation](https://nextjs.org/docs/app/building-your-application/deploying) for more details.
