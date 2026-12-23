-- Partial Goodreads import for KK (Kass), generated from the supplied CSV.
-- Replace KASS_ACCOUNT_EMAIL with the exact existing Supabase Auth email.
-- Run the complete script after schema.sql, kats-library-schema.sql, and
-- assign-library-owners.sql. Do not execute selected fragments.
--
-- Schema decision: retain public.kass_library, the existing owner-scoped
-- per-user edition/library table used by the app and protected by RLS.
-- A normalized public.books + user_books model is preferable for a shared
-- de-duplicated catalogue, but it does not represent per-user editions and
-- Goodreads-specific identifiers here. Migrating now risks cross-account
-- catalogue changes, so this import makes no schema or catalogue changes.
--
-- Source rows: 546; accepted title records: 457;
-- excluded rows with untrusted titles: 89; exact seed overlaps: 17;
-- repeated title/author groups retained as separate Goodreads rows: 3.
-- Valid field counts:
-- title 457; author 392; isbn 281;
-- isbn13 206; asin 303; pages 365;
-- avg_rating 398; date_pub 188;
-- date_started 75; book_read_at 95;
-- goodreads_date_added 409; format 401;
-- my_rating 0 (no valid numeric values in the source).
-- Review text, series fields, rating counts, ownership counts, and original-title
-- formatting are omitted. Invalid or ambiguous individual values become NULL.
-- date_pub uses only complete Date Pub (ed.) values; year-only dates are omitted.
-- Existing rows receive only missing bibliographic metadata; their personal
-- status, dates, ratings, shelves, notes, values, and titles are never changed.

begin;

create temporary table kass_import_target (
  user_id uuid primary key
) on commit drop;

create temporary table kass_goodreads_staging (
  goodreads_row integer primary key,
  book_title text not null,
  book_author text,
  isbn text,
  isbn13 text,
  asin text,
  pages integer,
  avg_rating numeric(3,2),
  date_pub date,
  date_started date,
  book_read_at date,
  goodreads_date_added date,
  format text,
  status text not null check (status in ('unread','reading','read'))
) on commit drop;

insert into kass_goodreads_staging (
  goodreads_row, book_title, book_author, isbn, isbn13, asin, pages, avg_rating, date_pub, date_started, book_read_at, goodreads_date_added, format, status
) values
  (2::integer, 'Aphrodite Made Me Do It'::text, 'Mateer, Trista'::text, '1771681748'::text, '9781771681742'::text, '1771681748'::text, 177::integer, 3.95::numeric, '2019-10-01'::date, '2021-11-16'::date, '2021-11-16'::date, '2021-11-16'::date, 'Paperback'::text, 'read'::text),
  (3::integer, 'Gilded'::text, 'Meyer, Marissa'::text, '1250618843'::text, '9781250618849'::text, '1250618843'::text, 502::integer, 3.85::numeric, '2021-11-02'::date, '2021-11-04'::date, '2022-08-24'::date, '2021-11-04'::date, 'Hardcover'::text, 'read'::text),
  (4::integer, 'The Ex Hex'::text, 'Sterling, Erin'::text, '006302747X'::text, '9780063027473'::text, '006302747X'::text, 308::integer, 3.46::numeric, '2021-09-28'::date, NULL::date, NULL::date, '2021-10-30'::date, 'Paperback'::text, 'unread'::text),
  (5::integer, 'Instructions for Dancing'::text, 'Yoon, Nicola'::text, NULL::text, NULL::text, 'B08LP93HVW'::text, 304::integer, 3.95::numeric, '2021-06-03'::date, NULL::date, NULL::date, '2021-10-11'::date, 'Kindle Edition'::text, 'unread'::text),
  (6::integer, 'Lore Olympus, Season 2'::text, NULL::text, NULL::text, NULL::text, NULL::text, 710::integer, 4.73::numeric, '2020-08-02'::date, '2021-09-30'::date, '2022-07-25'::date, '2021-09-30'::date, 'Webcomic'::text, 'read'::text),
  (7::integer, 'Men of the Harem, Vol. 1'::text, 'Herelee'::text, NULL::text, '9798400902451'::text, 'B0D91J9F3B'::text, 296::integer, 4.01::numeric, '2024-12-10'::date, '2021-09-30'::date, '2022-09-03'::date, '2021-09-30'::date, 'Paperback'::text, 'read'::text),
  (8::integer, 'House of Flame and Shadow'::text, 'Maas, Sarah J.'::text, '1681193094'::text, '9781681193090'::text, '1681193094'::text, 835::integer, 4.27::numeric, '2024-01-30'::date, '2024-02-26'::date, '2024-03-27'::date, '2021-09-29'::date, 'ebook'::text, 'read'::text),
  (9::integer, 'Hell Bent'::text, 'Bardugo, Leigh'::text, '1250313112'::text, '9781250313119'::text, 'B09W14K6JB'::text, 484::integer, 4.11::numeric, '2023-01-10'::date, NULL::date, NULL::date, '2021-09-29'::date, 'Kindle Edition'::text, 'read'::text),
  (10::integer, 'And I Darken'::text, 'White, Kiersten'::text, '0553522310'::text, '9780553522310'::text, '0553522310'::text, 475::integer, 3.8::numeric, '2016-06-28'::date, NULL::date, NULL::date, '2021-08-21'::date, 'Hardcover'::text, 'unread'::text),
  (11::integer, 'Crave'::text, 'Wolﬀ, Tracy'::text, '1640638954'::text, '9781640638952'::text, '1640638954'::text, 575::integer, 3.76::numeric, '2020-04-07'::date, NULL::date, NULL::date, '2021-08-21'::date, 'Hardcover'::text, 'unread'::text),
  (12::integer, 'The Boy Most Likely To'::text, 'Fitzpatrick, Huntley'::text, '0147519284'::text, '9780147519283'::text, '0147519284'::text, 434::integer, 3.76::numeric, '2015-08-18'::date, '2021-08-23'::date, '2021-08-30'::date, '2021-08-21'::date, 'Audio CD'::text, 'read'::text),
  (13::integer, 'Meeting Sang: Luke'::text, 'Stone, C.L.'::text, NULL::text, NULL::text, 'B0DT3R3YXC'::text, NULL::integer, 4.26::numeric, '2021-07-01'::date, '2021-06-27'::date, '2021-07-08'::date, '2021-06-27'::date, 'Kindle Edition'::text, 'read'::text),
  (14::integer, 'A Court of Mist and Fury'::text, 'Maas, Sarah J.'::text, '1681192713'::text, '9781681192710'::text, '1681192713'::text, 640::integer, 4.62::numeric, '2016-05-03'::date, NULL::date, NULL::date, '2021-05-31'::date, 'Hardcover'::text, 'read'::text),
  (15::integer, 'Love Her Wild'::text, NULL::text, '1501171232'::text, '9781501171239'::text, '1501171232'::text, 227::integer, 3.96::numeric, '2017-07-11'::date, NULL::date, NULL::date, '2021-04-24'::date, 'Paperback'::text, 'read'::text),
  (16::integer, 'The Academy - Cheat Sheets Remastered'::text, 'Stone, C.L.'::text, NULL::text, NULL::text, 'B09217NHYT'::text, 262::integer, 3.98::numeric, '2021-04-20'::date, '2021-04-10'::date, '2021-04-29'::date, '2021-04-10'::date, 'Kindle Edition'::text, 'read'::text),
  (17::integer, 'The Savior''s Champion'::text, 'Moreci, Jenna'::text, '0999735225'::text, '9780999735220'::text, 'B079DFV95X'::text, 510::integer, 3.74::numeric, '2018-04-24'::date, '2021-03-17'::date, NULL::date, '2021-03-17'::date, 'Kindle Edition'::text, 'read'::text),
  (18::integer, 'Midnight Sun'::text, 'Meyer, Stephenie'::text, '031670704X'::text, '9780316707046'::text, '031670704X'::text, 662::integer, 3.76::numeric, '2020-08-04'::date, NULL::date, NULL::date, '2021-02-15'::date, 'Hardcover'::text, 'read'::text),
  (19::integer, 'Lore'::text, 'Bracken, Alexandra'::text, '1484778200'::text, '9781484778203'::text, '1484778200'::text, 480::integer, 3.73::numeric, '2021-01-05'::date, '2021-02-11'::date, NULL::date, '2021-02-11'::date, 'Hardcover'::text, 'read'::text),
  (20::integer, '1 Night'::text, 'Lopez, Bethany'::text, NULL::text, NULL::text, 'B077T5KK35'::text, 54::integer, 3.64::numeric, NULL::date, '2021-01-17'::date, '2021-02-07'::date, '2021-01-17'::date, 'Kindle Edition'::text, 'read'::text),
  (21::integer, 'The Penderwicks on Gardam Street'::text, 'Birdsall, Jeanne'::text, '0375840907'::text, '9780375840906'::text, '0375840907'::text, 320::integer, 4.33::numeric, '2008-04-08'::date, NULL::date, NULL::date, '2021-01-04'::date, 'Hardcover'::text, 'read'::text),
  (22::integer, 'Regretting You'::text, 'Hoover, Colleen'::text, '154201641X'::text, '9781542016414'::text, 'B07SH5V2NB'::text, 363::integer, 4.09::numeric, '2019-12-10'::date, NULL::date, NULL::date, '2020-10-31'::date, 'Kindle Edition'::text, 'read'::text),
  (23::integer, 'Remember Me?'::text, 'Kinsella, Sophie'::text, NULL::text, NULL::text, NULL::text, 352::integer, 3.81::numeric, NULL::date, NULL::date, NULL::date, '2020-10-31'::date, 'Hardcover'::text, 'unread'::text),
  (24::integer, 'I''ve Got Your Number'::text, 'Kinsella, Sophie'::text, '0385342063'::text, '9780385342063'::text, '0385342063'::text, 448::integer, 3.94::numeric, '2012-02-14'::date, NULL::date, NULL::date, '2020-10-31'::date, 'Hardcover'::text, 'unread'::text),
  (25::integer, 'The Perks of Being a Wallﬂower'::text, 'Chbosky, Stephen'::text, NULL::text, NULL::text, 'B00QPHG1ZK'::text, 240::integer, 4.24::numeric, NULL::date, NULL::date, NULL::date, '2020-10-31'::date, 'Hardcover'::text, 'unread'::text),
  (26::integer, 'Looking for Alaska'::text, 'Green, John'::text, '1435249151'::text, '9781435249158'::text, '1435249151'::text, 221::integer, 3.96::numeric, '2006-12-28'::date, NULL::date, NULL::date, '2020-10-31'::date, 'Paperback'::text, 'unread'::text),
  (27::integer, 'Turtles All the Way Down'::text, 'Green, John'::text, '0525555366'::text, '9780525555360'::text, '0525555366'::text, 290::integer, 3.87::numeric, '2017-10-10'::date, NULL::date, NULL::date, '2020-10-31'::date, 'Hardcover'::text, 'unread'::text),
  (28::integer, 'Ninth House'::text, 'Bardugo, Leigh'::text, '1250313074'::text, '9781250313072'::text, '1250313074'::text, 480::integer, 4::numeric, '2019-10-08'::date, NULL::date, NULL::date, '2020-10-31'::date, 'Hardcover'::text, 'read'::text),
  (29::integer, 'Twilight'::text, 'Meyer, Stephenie'::text, '0316015849'::text, '9780316015844'::text, '0316015849'::text, 498::integer, 3.68::numeric, '2006-09-06'::date, NULL::date, NULL::date, '2020-10-31'::date, 'Paperback'::text, 'read'::text),
  (30::integer, 'Where the Crawdads Sing'::text, 'Owens, Delia'::text, '0735219117'::text, '9780735219113'::text, '0735219117'::text, 384::integer, 4.37::numeric, '2018-08-14'::date, NULL::date, NULL::date, '2020-10-31'::date, 'ebook'::text, 'unread'::text),
  (31::integer, 'Hatchet'::text, 'Paulsen, Gary'::text, NULL::text, NULL::text, NULL::text, 208::integer, 3.8::numeric, '2000-04-01'::date, NULL::date, NULL::date, '2020-10-31'::date, 'Hardcover'::text, 'read'::text),
  (32::integer, 'Holes'::text, 'Sachar, Louis'::text, '0439244196'::text, '9780439244190'::text, '0439244196'::text, 233::integer, 4.02::numeric, '2000-09-02'::date, NULL::date, NULL::date, '2020-10-31'::date, 'Paperback'::text, 'read'::text),
  (33::integer, 'Number the Stars'::text, 'Lowry, Lois'::text, '0440227534'::text, '9780440227533'::text, '0440227534'::text, 137::integer, 4.2::numeric, '1998-02-09'::date, NULL::date, NULL::date, '2020-10-31'::date, 'Mass Market Paperback'::text, 'read'::text),
  (34::integer, 'P.S. I Like You'::text, 'West, Kasie'::text, '0545850975'::text, '9780545850971'::text, '0545850975'::text, 329::integer, 4.04::numeric, '2016-07-26'::date, NULL::date, NULL::date, '2020-10-31'::date, 'Hardcover'::text, 'unread'::text),
  (35::integer, 'The Selection'::text, 'Cass, Kiera'::text, '0062059939'::text, '9780062059932'::text, 'B00BG7DY04'::text, 336::integer, 4.07::numeric, '2012-04-24'::date, NULL::date, NULL::date, '2020-10-31'::date, 'Hardcover'::text, 'unread'::text),
  (36::integer, 'Frankly in Love'::text, 'Yoon, David'::text, '1984812203'::text, '9781984812209'::text, '1984812203'::text, 432::integer, 3.7::numeric, '2019-09-10'::date, NULL::date, NULL::date, '2020-10-31'::date, 'Hardcover'::text, 'unread'::text),
  (37::integer, 'Graceling'::text, 'Cashore, Kristin'::text, '015206396X'::text, '9780152063962'::text, '015206396X'::text, 471::integer, 4.06::numeric, '2008-10-01'::date, NULL::date, NULL::date, '2020-10-31'::date, 'Hardcover'::text, 'unread'::text),
  (38::integer, 'Second Chance Summer'::text, 'Matson, Morgan'::text, '1416990674'::text, '9781416990673'::text, '1416990674'::text, 468::integer, 4.11::numeric, '2012-05-08'::date, NULL::date, NULL::date, '2020-10-31'::date, 'Hardcover'::text, 'unread'::text),
  (39::integer, 'The Cruel Prince'::text, 'Black, Holly'::text, '0316310271'::text, '9780316310277'::text, '0316310271'::text, 384::integer, 4::numeric, '2018-01-02'::date, '2022-11-29'::date, '2022-12-11'::date, '2020-10-31'::date, 'Hardcover'::text, 'read'::text),
  (40::integer, 'Serpent & Dove'::text, 'Mahurin, Shelby'::text, NULL::text, NULL::text, 'B0DT2LTWR9'::text, 513::integer, 3.96::numeric, '2019-09-03'::date, NULL::date, NULL::date, '2020-10-31'::date, 'Hardcover'::text, 'unread'::text),
  (41::integer, 'Furyborn'::text, 'Legrand, Claire'::text, '1492656623'::text, '9781492656623'::text, '1492656623'::text, 497::integer, 3.77::numeric, '2018-05-22'::date, NULL::date, NULL::date, '2020-10-31'::date, 'Hardcover'::text, 'unread'::text),
  (42::integer, 'A Curse So Dark and Lonely'::text, 'Kemmerer, Brigid'::text, '1681195089'::text, '9781681195087'::text, '1681195089'::text, 484::integer, 3.95::numeric, '2019-01-29'::date, NULL::date, NULL::date, '2020-10-31'::date, 'Hardcover'::text, 'unread'::text),
  (43::integer, 'Sorcery of Thorns'::text, 'Rogerson, Margaret'::text, '1481497618'::text, '9781481497619'::text, '1481497618'::text, 456::integer, 4.03::numeric, '2019-06-04'::date, NULL::date, NULL::date, '2020-10-31'::date, 'Hardcover'::text, 'unread'::text),
  (44::integer, 'The Wrath and the Dawn'::text, 'Ahdieh, Renee'::text, '0399171614'::text, '9780399171611'::text, '0399171614'::text, 416::integer, 4.04::numeric, '2015-05-12'::date, NULL::date, NULL::date, '2020-10-31'::date, 'Hardcover'::text, 'unread'::text),
  (45::integer, 'Vampire Academy'::text, 'Mead, Richelle'::text, '159514174X'::text, '9781595141743'::text, '159514174X'::text, 332::integer, 4.1::numeric, '2007-08-16'::date, NULL::date, NULL::date, '2020-10-31'::date, 'Paperback'::text, 'unread'::text),
  (46::integer, 'From Blood and Ash'::text, 'Armentrout, Jennifer L.'::text, '1952457017'::text, '9781952457012'::text, '1952457017'::text, 622::integer, 4.2::numeric, '2020-03-30'::date, NULL::date, NULL::date, '2020-10-31'::date, 'ebook'::text, 'unread'::text),
  (47::integer, 'The Conspiracy of Us'::text, 'Hall, Maggie'::text, '0399166505'::text, '9780399166501'::text, '0399166505'::text, 324::integer, 3.85::numeric, '2015-01-13'::date, NULL::date, NULL::date, '2020-10-31'::date, 'Hardcover'::text, 'unread'::text),
  (48::integer, 'One of Us Is Lying'::text, 'McManus, Karen'::text, NULL::text, NULL::text, 'B0FSKJDXC3'::text, 360::integer, 3.9::numeric, '2017-05-30'::date, NULL::date, NULL::date, '2020-10-31'::date, 'ebook'::text, 'unread'::text),
  (49::integer, 'Two Can Keep a Secret'::text, 'McManus, Karen'::text, '1524714720'::text, '9781524714727'::text, '1524714720'::text, 329::integer, 3.91::numeric, '2019-01-08'::date, NULL::date, NULL::date, '2020-10-31'::date, 'Hardcover'::text, 'unread'::text),
  (50::integer, 'Aurora Rising'::text, 'Kaufman, Amie'::text, '1524720968'::text, '9781524720964'::text, '1524720968'::text, 473::integer, 4.09::numeric, '2019-05-07'::date, NULL::date, NULL::date, '2020-10-31'::date, 'Hardcover'::text, 'unread'::text),
  (51::integer, 'God''s Grandeur and Other Poems'::text, 'Hopkins, Gerard Manley'::text, '0486287297'::text, '9780486287294'::text, '0486287297'::text, 54::integer, 4.03::numeric, '1995-10-24'::date, NULL::date, NULL::date, '2020-10-27'::date, 'Mass Market Paperback'::text, 'read'::text),
  (52::integer, 'Dover Beach'::text, 'Arnold, Matthew'::text, NULL::text, NULL::text, 'B0080YZEVS'::text, 154::integer, 3.89::numeric, '2012-05-05'::date, NULL::date, NULL::date, '2020-10-27'::date, 'Kindle Edition'::text, 'read'::text),
  (53::integer, 'The Road Not Taken and Other Poems'::text, 'Frost, Robert'::text, '0486275507'::text, '9780486275505'::text, '0486275507'::text, 49::integer, 4.27::numeric, '1993-04-19'::date, NULL::date, NULL::date, '2020-10-27'::date, 'Paperback'::text, 'read'::text),
  (54::integer, 'A Valediction Forbidding Mourning'::text, 'Donne, John'::text, NULL::text, NULL::text, 'B006T368TO'::text, 2::integer, 3.94::numeric, '2012-01-02'::date, NULL::date, NULL::date, '2020-10-27'::date, 'Kindle Edition'::text, 'read'::text),
  (55::integer, 'Introduction to Poetry'::text, 'Collins, Billy'::text, NULL::text, NULL::text, 'B0FSKPQVBJ'::text, NULL::integer, 3.53::numeric, NULL::date, NULL::date, NULL::date, '2020-10-27'::date, 'Unknown Binding'::text, 'read'::text),
  (56::integer, 'Metaphors'::text, 'Plath, Sylvia'::text, NULL::text, NULL::text, 'B0DTWXYS3J'::text, NULL::integer, 3.93::numeric, NULL::date, NULL::date, NULL::date, '2020-10-27'::date, 'Unknown Binding'::text, 'read'::text),
  (57::integer, 'The Red Wheelbarrow'::text, 'Williams, William Carlos'::text, NULL::text, NULL::text, 'B0DM1S1HSQ'::text, 1::integer, 3.9::numeric, '2012-11-09'::date, NULL::date, NULL::date, '2020-10-27'::date, 'Paperback'::text, 'read'::text),
  (58::integer, 'Sonnet 18'::text, 'Shakespeare, William'::text, NULL::text, NULL::text, 'B006RBAKYM'::text, 2::integer, 4.15::numeric, '2011-12-29'::date, NULL::date, NULL::date, '2020-10-27'::date, 'Kindle Edition'::text, 'read'::text),
  (59::integer, 'Dulce et Decorum Est'::text, 'Owen, Wilfred'::text, NULL::text, NULL::text, 'B0DTSBCM7C'::text, NULL::integer, 4.36::numeric, NULL::date, NULL::date, NULL::date, '2020-10-27'::date, 'ebook'::text, 'read'::text),
  (60::integer, 'The Necklace and Other Short Stories'::text, 'Maupassant, Guy de'::text, '0486270645'::text, '9780486270647'::text, '0486270645'::text, 128::integer, 3.94::numeric, '1992-02-05'::date, NULL::date, NULL::date, '2020-10-27'::date, 'Paperback'::text, 'read'::text),
  (61::integer, 'Hills Like White Elephants'::text, 'Hemingway, Ernest'::text, NULL::text, NULL::text, NULL::text, 6::integer, 3.82::numeric, NULL::date, NULL::date, NULL::date, '2020-10-27'::date, 'Paperback'::text, 'read'::text),
  (62::integer, 'Flowering Judas and Other Stories'::text, 'Porter, Katherine Anne'::text, NULL::text, NULL::text, 'B0DSZXSTC1'::text, 285::integer, 3.67::numeric, NULL::date, NULL::date, NULL::date, '2020-10-27'::date, 'Hardcover'::text, 'read'::text),
  (63::integer, 'The Lottery'::text, 'Jackson, Shirley'::text, '1563127873'::text, '9781563127878'::text, '1563127873'::text, 30::integer, 4.02::numeric, NULL::date, NULL::date, NULL::date, '2020-10-27'::date, 'Paperback'::text, 'read'::text),
  (64::integer, 'Sonny''s Blues'::text, 'Baldwin, James'::text, '3125765005'::text, '9783125765009'::text, '3125765005'::text, 88::integer, 4.33::numeric, '1994-11-01'::date, NULL::date, NULL::date, '2020-10-27'::date, 'Paperback'::text, 'read'::text),
  (65::integer, 'Everyday Use'::text, 'Walker, Alice'::text, '0813520762'::text, '9780813520766'::text, '0813520762'::text, 240::integer, 3.89::numeric, '1994-06-01'::date, NULL::date, NULL::date, '2020-10-27'::date, 'Paperback'::text, 'read'::text),
  (66::integer, 'The Most Dangerous Game'::text, 'Connell, Richard'::text, '1599869691'::text, '9781599869698'::text, '1599869691'::text, 48::integer, 3.95::numeric, '2006-07-02'::date, NULL::date, NULL::date, '2020-10-27'::date, 'Paperback'::text, 'read'::text),
  (67::integer, 'Because I Could Not Stop for Death'::text, 'Dickinson, Emily'::text, NULL::text, NULL::text, 'B006RDINI0'::text, 5::integer, 4.23::numeric, '2011-12-29'::date, NULL::date, NULL::date, '2020-10-27'::date, 'Kindle Edition'::text, 'read'::text),
  (68::integer, 'The Yellow Wall-Paper'::text, 'Gilman, Charlotte Perkins'::text, '1558611584'::text, '9781558611580'::text, '1558611584'::text, 62::integer, 4.06::numeric, '1996-09-01'::date, NULL::date, NULL::date, '2020-10-06'::date, 'Paperback'::text, 'read'::text),
  (69::integer, 'Amber the Orange Fairy'::text, 'Meadows, Daisy'::text, '0439744652'::text, '9780439744652'::text, '0439744652'::text, 80::integer, 3.9::numeric, '2005-05-01'::date, NULL::date, NULL::date, '2020-09-29'::date, 'Paperback'::text, 'read'::text),
  (70::integer, 'Ruby the Red Fairy'::text, 'Meadows, Daisy'::text, '043973861X'::text, '9780439738613'::text, '043973861X'::text, 65::integer, 3.93::numeric, '2005-05-01'::date, NULL::date, NULL::date, '2020-09-29'::date, 'Paperback'::text, 'read'::text),
  (71::integer, 'The Witch and the Bull - tome 1'::text, 'Moonsia'::text, '2226499644'::text, '9782226499646'::text, '2226499644'::text, 256::integer, 4.23::numeric, '2025-01-22'::date, NULL::date, NULL::date, '2020-09-23'::date, 'Paperback'::text, 'read'::text),
  (72::integer, 'In the Bleak Midwinter;'::text, NULL::text, NULL::text, NULL::text, NULL::text, NULL::integer, 4.33::numeric, NULL::date, NULL::date, NULL::date, '2020-09-23'::date, NULL::text, 'read'::text),
  (73::integer, 'House of Stars'::text, NULL::text, NULL::text, NULL::text, NULL::text, NULL::integer, 4.22::numeric, NULL::date, NULL::date, NULL::date, '2020-09-23'::date, NULL::text, 'read'::text),
  (74::integer, 'NOT A BOOK: Lore Olympus, Season 1'::text, NULL::text, NULL::text, NULL::text, NULL::text, NULL::integer, 4.59::numeric, '2018-03-04'::date, NULL::date, NULL::date, '2020-09-23'::date, 'Webcomic'::text, 'read'::text),
  (75::integer, 'Freaking Romance'::text, NULL::text, NULL::text, NULL::text, NULL::text, 79::integer, 4.29::numeric, NULL::date, NULL::date, NULL::date, '2020-09-23'::date, NULL::text, 'read'::text),
  (76::integer, 'The Monkey''s Paw'::text, 'Jacobs, W.W.'::text, '1583419195'::text, '9781583419199'::text, '1583419195'::text, 32::integer, 3.83::numeric, '2010-01-01'::date, NULL::date, NULL::date, '2020-09-23'::date, 'Library Binding'::text, 'read'::text),
  (77::integer, 'The Raven'::text, 'Poe, Edgar Allan'::text, '0486290727'::text, '9780486290720'::text, '0486290727'::text, 64::integer, 4.29::numeric, '1996-04-25'::date, NULL::date, NULL::date, '2020-09-23'::date, 'Paperback'::text, 'read'::text),
  (78::integer, 'SubZero'::text, NULL::text, NULL::text, NULL::text, NULL::text, NULL::integer, 4.21::numeric, NULL::date, NULL::date, NULL::date, '2020-09-22'::date, 'ebook'::text, 'read'::text),
  (79::integer, 'Last of the Breed'::text, 'L''Amour, Louis'::text, NULL::text, NULL::text, 'B0DSZTZVMV'::text, 371::integer, 4.27::numeric, '2005-03-29'::date, NULL::date, NULL::date, '2020-09-15'::date, 'Paperback'::text, 'read'::text),
  (80::integer, 'Always Red'::text, 'Ronin, Isabelle'::text, '1492658480'::text, '9781492658481'::text, '1492658480'::text, 378::integer, 3.86::numeric, '2017-11-07'::date, NULL::date, NULL::date, '2020-08-07'::date, 'Paperback'::text, 'unread'::text),
  (81::integer, 'When Villains Rise'::text, 'Schaeﬀer, Rebecca'::text, '1328863611'::text, '9781328863614'::text, '1328863611'::text, 384::integer, 4.19::numeric, '2020-09-08'::date, '2021-02-07'::date, '2021-08-07'::date, '2020-07-20'::date, 'ebook'::text, 'read'::text),
  (82::integer, 'Not Even Bones'::text, 'Schaeﬀer, Rebecca'::text, NULL::text, NULL::text, NULL::text, NULL::integer, 4.37::numeric, NULL::date, NULL::date, NULL::date, '2020-07-20'::date, NULL::text, 'read'::text),
  (83::integer, 'Only Ashes Remain'::text, 'Schaeﬀer, Rebecca'::text, NULL::text, NULL::text, 'B0DM2BFG63'::text, 432::integer, 4.15::numeric, '2019-09-03'::date, '2021-01-05'::date, '2021-01-07'::date, '2020-07-20'::date, 'Hardcover'::text, 'read'::text),
  (84::integer, 'Not Even Bones'::text, 'Schaeﬀer, Rebecca'::text, '132886359X'::text, '9781328863591'::text, '132886359X'::text, 368::integer, 4.12::numeric, '2018-09-04'::date, '2020-07-20'::date, '2020-07-24'::date, '2020-07-20'::date, 'ebook'::text, 'read'::text),
  (85::integer, 'Chain of Gold'::text, 'Clare, Cassandra'::text, '1481431870'::text, '9781481431873'::text, '1481431870'::text, 582::integer, 4.36::numeric, '2020-03-03'::date, NULL::date, NULL::date, '2020-07-12'::date, 'Hardcover'::text, 'unread'::text),
  (86::integer, 'The Raven Four'::text, 'Sorensen, Jessica'::text, NULL::text, NULL::text, 'B0DV9193BD'::text, NULL::integer, 3.97::numeric, NULL::date, '2020-06-23'::date, '2020-06-23'::date, '2020-06-23'::date, NULL::text, 'read'::text),
  (87::integer, 'The Art of Being Friends'::text, 'Sorensen, Jessica'::text, NULL::text, NULL::text, 'B07RY4G28H'::text, NULL::integer, 3.86::numeric, '2019-09-14'::date, '2020-06-23'::date, '2020-06-23'::date, '2020-06-23'::date, 'Kindle Edition'::text, 'read'::text),
  (88::integer, '15 Minutes'::text, 'Lopez, Bethany'::text, NULL::text, NULL::text, 'B00O9GAJ84'::text, 190::integer, 4.11::numeric, '2014-11-04'::date, '2020-06-22'::date, '2020-06-22'::date, '2020-06-22'::date, 'Kindle Edition'::text, 'read'::text),
  (89::integer, 'Of Sea and Song'::text, 'Hahn, Chanda'::text, NULL::text, NULL::text, 'B0DV25FQPL'::text, 310::integer, 4.13::numeric, NULL::date, NULL::date, NULL::date, '2020-06-20'::date, 'Unknown Binding'::text, 'unread'::text),
  (90::integer, 'Of Glass and Glamour'::text, 'Hahn, Chanda'::text, '195044015X'::text, '9781950440153'::text, '195044015X'::text, 310::integer, 4.09::numeric, NULL::date, NULL::date, NULL::date, '2020-06-20'::date, 'Hardcover'::text, 'unread'::text),
  (91::integer, 'Of Beast and Beauty'::text, 'Hahn, Chanda'::text, '1950440052'::text, '9781950440054'::text, 'B07QSDT9KP'::text, 310::integer, 3.9::numeric, '2019-06-18'::date, NULL::date, NULL::date, '2020-06-20'::date, 'Kindle Edition'::text, 'unread'::text),
  (92::integer, 'Forever'::text, 'Hahn, Chanda'::text, '0996104828'::text, '9780996104821'::text, '0996104828'::text, 299::integer, 4.35::numeric, '2015-06-08'::date, NULL::date, NULL::date, '2020-06-20'::date, 'ebook'::text, 'unread'::text),
  (93::integer, 'The Love Interest'::text, 'Dietrich, Cale'::text, '125010713X'::text, '9781250107138'::text, '125010713X'::text, 377::integer, 3.2::numeric, '2017-05-16'::date, NULL::date, NULL::date, '2020-06-03'::date, 'Hardcover'::text, 'unread'::text),
  (94::integer, 'Shatter Me Series 3-Book Box Set'::text, 'Maﬁ, Tahereh'::text, '0062563084'::text, '9780062563088'::text, '0062563084'::text, NULL::integer, 4.4::numeric, '2016-08-02'::date, NULL::date, NULL::date, '2020-05-08'::date, 'Paperback'::text, 'read'::text),
  (95::integer, 'The One You Want'::text, 'Showalter, Gena'::text, '1460380215'::text, '9781460380215'::text, '1460380215'::text, 109::integer, 3.78::numeric, '2015-03-01'::date, NULL::date, NULL::date, '2020-04-22'::date, 'ebook'::text, 'read'::text),
  (96::integer, 'Magenta Mine'::text, 'Henderson, Janet Elizabeth'::text, NULL::text, NULL::text, 'B0FSKRCF45'::text, 198::integer, 3.96::numeric, '2015-02-03'::date, NULL::date, NULL::date, '2020-04-22'::date, 'Paperback'::text, 'read'::text),
  (97::integer, 'Some Kind of Normal'::text, 'Stone, Juliana'::text, '1402291507'::text, '9781402291500'::text, '1402291507'::text, 311::integer, 3.68::numeric, '2015-05-05'::date, NULL::date, NULL::date, '2020-04-22'::date, 'Hardcover'::text, 'read'::text),
  (98::integer, 'My Life with the Walter Boys'::text, 'Novak, Ali'::text, '1402297874'::text, '9781402297878'::text, 'B00HYGRVRI'::text, 368::integer, 3.76::numeric, '2014-03-01'::date, NULL::date, NULL::date, '2020-04-22'::date, 'Kindle Edition'::text, 'read'::text),
  (99::integer, 'Boys Like You'::text, 'Stone, Juliana'::text, '1492603295'::text, '9781492603290'::text, '1492603295'::text, 304::integer, 3.91::numeric, '2015-04-07'::date, NULL::date, NULL::date, '2020-04-22'::date, 'Paperback'::text, 'read'::text),
  (100::integer, 'Going Rogue'::text, 'Benway, Robin'::text, '0802736041'::text, '9780802736048'::text, '0802736041'::text, 320::integer, 3.93::numeric, '2014-01-14'::date, NULL::date, NULL::date, '2020-04-15'::date, 'Hardcover'::text, 'unread'::text),
  (101::integer, 'The Summer I Turned Pretty Trilogy'::text, 'Han, Jenny'::text, '144244228X'::text, '9781442442283'::text, '144244228X'::text, 896::integer, 4.17::numeric, '2011-05-24'::date, NULL::date, NULL::date, '2020-04-05'::date, 'ebook'::text, 'read'::text),
  (102::integer, 'Always and Forever, Lara Jean'::text, 'Han, Jenny'::text, '1481430483'::text, '9781481430487'::text, '1481430483'::text, 325::integer, 3.99::numeric, '2017-05-02'::date, '2020-04-11'::date, NULL::date, '2020-04-05'::date, 'Hardcover'::text, 'read'::text),
  (103::integer, 'P.S. I Still Love You'::text, 'Han, Jenny'::text, '1442426748'::text, '9781442426740'::text, '1442426748'::text, 337::integer, 4::numeric, '2017-01-31'::date, '2020-04-04'::date, '2020-04-11'::date, '2020-04-04'::date, 'Paperback'::text, 'read'::text),
  (104::integer, 'Gone'::text, 'Stone, C.L.'::text, NULL::text, NULL::text, 'B0DN8FSC61'::text, NULL::integer, 3.87::numeric, NULL::date, NULL::date, NULL::date, '2020-03-27'::date, 'Unknown Binding'::text, 'unread'::text),
  (105::integer, 'Celeste'::text, 'Stone, C.L.'::text, NULL::text, NULL::text, 'B082BGRTVV'::text, 193::integer, 4.17::numeric, '2020-03-15'::date, NULL::date, NULL::date, '2020-03-27'::date, 'Kindle Edition'::text, 'unread'::text),
  (106::integer, 'House of Earth and Blood'::text, 'Maas, Sarah J.'::text, '1635574056'::text, '9781635574050'::text, 'B08GX2J43Q'::text, 764::integer, 4.45::numeric, '2020-03-03'::date, NULL::date, NULL::date, '2020-03-27'::date, 'Kindle Edition'::text, 'read'::text),
  (107::integer, 'Still With Me'::text, 'Cunsolo, Jessica'::text, NULL::text, NULL::text, 'B0DTXMKCFF'::text, NULL::integer, 4.13::numeric, NULL::date, NULL::date, NULL::date, '2020-02-01'::date, 'ebook'::text, 'read'::text),
  (108::integer, 'Stay With Me'::text, 'Cunsolo, Jessica'::text, NULL::text, NULL::text, 'B0DT27TFDV'::text, NULL::integer, 4.07::numeric, NULL::date, NULL::date, NULL::date, '2020-02-01'::date, 'ebook'::text, 'read'::text),
  (109::integer, 'She''s With Me'::text, 'Cunsolo, Jessica'::text, '1989365027'::text, '9781989365021'::text, '1989365027'::text, 328::integer, 4.05::numeric, '2020-01-07'::date, NULL::date, NULL::date, '2020-02-01'::date, 'Paperback'::text, 'read'::text),
  (110::integer, 'Better Together'::text, 'Riccio, Christine'::text, '1250760070'::text, '9781250760074'::text, 'B08FZ9DDFZ'::text, 400::integer, 3.38::numeric, '2021-06-01'::date, '2021-06-08'::date, NULL::date, '2020-01-29'::date, 'Kindle Edition'::text, 'read'::text),
  (111::integer, 'Waking up in Vegas'::text, 'Preston, Natasha'::text, NULL::text, NULL::text, 'B0DWTVDFVX'::text, 358::integer, 4.02::numeric, '2019-12-06'::date, NULL::date, NULL::date, '2020-01-16'::date, 'ebook'::text, 'read'::text),
  (112::integer, 'To Best the Boys'::text, 'Weber, Mary'::text, '0718080963'::text, '9780718080969'::text, '0718080963'::text, 314::integer, 3.68::numeric, '2019-03-19'::date, '2019-10-19'::date, '2019-12-28'::date, '2019-10-19'::date, 'Hardcover'::text, 'read'::text),
  (113::integer, 'The Chemist'::text, 'Meyer, Stephenie'::text, '0316387843'::text, '9780316387842'::text, '0316387843'::text, 521::integer, 3.76::numeric, '2017-07-11'::date, '2019-10-03'::date, NULL::date, '2019-10-03'::date, 'Paperback'::text, 'read'::text),
  (114::integer, 'The Beautiful'::text, 'Ahdieh, Renee'::text, '1524738174'::text, '9781524738174'::text, '1524738174'::text, 448::integer, 3.64::numeric, '2019-10-08'::date, NULL::date, NULL::date, '2019-10-02'::date, 'Hardcover'::text, 'unread'::text),
  (115::integer, 'Reasons to Stay Alive'::text, 'Haig, Matt'::text, '0143128728'::text, '9780143128724'::text, '0143128728'::text, 256::integer, 4.05::numeric, '2016-02-23'::date, NULL::date, NULL::date, '2019-08-19'::date, 'Paperback'::text, 'unread'::text),
  (116::integer, 'Evelyn (Charleston''s Leading Ladies Book 1)'::text, 'Stone, C.L.'::text, NULL::text, NULL::text, 'B0DM266HK1'::text, NULL::integer, 3.87::numeric, '2019-07-23'::date, '2020-03-27'::date, NULL::date, '2019-07-28'::date, 'ebook'::text, 'read'::text),
  (117::integer, 'Fighting Back: A Shadow Falls Novella'::text, 'Hunter, C.C.'::text, NULL::text, NULL::text, 'B07RYP24XC'::text, 94::integer, 4.11::numeric, '2019-05-19'::date, '2020-07-19'::date, '2020-07-24'::date, '2019-07-26'::date, 'Kindle Edition'::text, 'read'::text),
  (118::integer, 'Fierce'::text, 'Hunter, C.C.'::text, '1250187265'::text, '9781250187260'::text, 'B077FLGVR2'::text, 133::integer, 4.36::numeric, '2017-12-05'::date, '2019-08-17'::date, '2019-08-17'::date, '2019-07-16'::date, 'Kindle Edition'::text, 'read'::text),
  (119::integer, 'Ghosts of the Shadow Market'::text, 'Clare, Cassandra'::text, '1406385379'::text, '9781406385373'::text, '1406385379'::text, 617::integer, 4.26::numeric, '2019-06-04'::date, NULL::date, NULL::date, '2019-06-24'::date, 'Paperback'::text, 'unread'::text),
  (120::integer, 'Queen of Air and Darkness'::text, 'Clare, Cassandra'::text, '1442468459'::text, '9781442468450'::text, 'B075RS5MSP'::text, 893::integer, 4.32::numeric, '2018-12-04'::date, NULL::date, NULL::date, '2019-06-10'::date, 'Kindle Edition'::text, 'unread'::text),
  (121::integer, 'House of Sky and Breath'::text, 'Maas, Sarah J.'::text, '1408884429'::text, '9781408884423'::text, '1408884429'::text, 805::integer, 4.4::numeric, '2022-02-15'::date, NULL::date, NULL::date, '2019-05-28'::date, 'Hardcover'::text, 'read'::text),
  (122::integer, 'Supernova'::text, 'Meyer, Marissa'::text, '1250078385'::text, '9781250078384'::text, '1250078385'::text, 622::integer, 4.37::numeric, '2019-11-05'::date, NULL::date, NULL::date, '2019-05-27'::date, 'Hardcover'::text, 'unread'::text),
  (123::integer, 'Stolen'::text, 'Christopher, Lucy'::text, '1906427135'::text, '9781906427139'::text, '1906427135'::text, 304::integer, 3.89::numeric, '2009-05-04'::date, '2019-05-03'::date, '2019-05-03'::date, '2019-05-03'::date, 'Paperback'::text, 'read'::text),
  (124::integer, 'This Girl'::text, 'Hoover, Colleen'::text, '938326019X'::text, NULL::text, 'B00BOVFLD0'::text, 306::integer, 3.68::numeric, '2013-04-30'::date, '2022-04-28'::date, '2022-04-30'::date, '2019-04-08'::date, 'Kindle Edition'::text, 'read'::text),
  (125::integer, 'Point of Retreat'::text, 'Hoover, Colleen'::text, NULL::text, NULL::text, 'B0095WD4P2'::text, 277::integer, 4.09::numeric, '2012-08-10'::date, '2022-04-10'::date, '2022-04-11'::date, '2019-04-08'::date, 'Kindle Edition'::text, 'read'::text),
  (126::integer, 'Imagine Me (Shatter Me, #6'::text, NULL::text, '006267644X'::text, '9780062676443'::text, '006267644X'::text, 450::integer, 4.02::numeric, '2020-03-31'::date, '2020-12-17'::date, '2022-01-04'::date, '2019-03-19'::date, 'ebook'::text, 'read'::text),
  (127::integer, 'Reveal Me'::text, 'Maﬁ, Tahereh'::text, NULL::text, NULL::text, 'B07MLS4PY3'::text, 112::integer, 3.96::numeric, '2019-10-08'::date, NULL::date, NULL::date, '2019-03-19'::date, 'Kindle Edition'::text, 'unread'::text),
  (128::integer, 'Defy Me (Shatter Me, #5'::text, NULL::text, '0062676393'::text, '9780062676399'::text, '0062676393'::text, 357::integer, 4.27::numeric, '2019-04-02'::date, '2019-06-21'::date, '2019-06-23'::date, '2019-03-19'::date, 'Hardcover'::text, 'read'::text),
  (129::integer, 'Shadow Me'::text, 'Maﬁ, Tahereh'::text, '0062906267'::text, '9780062906267'::text, 'B07H567VPP'::text, 69::integer, 3.95::numeric, '2019-03-05'::date, NULL::date, NULL::date, '2019-03-19'::date, 'Kindle Edition'::text, 'read'::text),
  (130::integer, 'Restore Me (Shatter Me, #4'::text, NULL::text, '0062676369'::text, '9780062676368'::text, '0062676369'::text, 448::integer, 4.13::numeric, '2018-03-06'::date, NULL::date, NULL::date, '2019-03-19'::date, 'Hardcover'::text, 'read'::text),
  (131::integer, 'Ignite Me (Shatter Me, #3'::text, NULL::text, '006208559X'::text, '9780062085597'::text, 'B07H56SK9J'::text, 408::integer, 4.44::numeric, '2014-02-04'::date, NULL::date, NULL::date, '2019-03-19'::date, 'Kindle Edition'::text, 'read'::text),
  (132::integer, 'Fracture Me'::text, 'Maﬁ, Tahereh'::text, '0062284835'::text, '9780062284839'::text, 'B07H51TRTL'::text, 72::integer, 3.33::numeric, '2013-12-17'::date, NULL::date, NULL::date, '2019-03-19'::date, 'Kindle Edition'::text, 'read'::text),
  (133::integer, 'Destroy Me'::text, 'Maﬁ, Tahereh'::text, NULL::text, NULL::text, 'B0076790LA'::text, 133::integer, 3.93::numeric, '2012-10-02'::date, '2019-06-17'::date, '2019-06-17'::date, '2019-03-19'::date, 'Kindle Edition'::text, 'read'::text),
  (134::integer, 'Unravel Me (Shatter Me, #2'::text, NULL::text, '0062085530'::text, '9780062085535'::text, '0062085530'::text, 480::integer, 4.09::numeric, '2013-02-05'::date, NULL::date, NULL::date, '2019-03-19'::date, 'Hardcover'::text, 'read'::text),
  (135::integer, 'Debutantes & Daggers'::text, 'Hawkins, Rachel'::text, '0451478681'::text, '9780451478689'::text, '0451478681'::text, 656::integer, 3.7::numeric, '2017-07-04'::date, '2019-03-08'::date, NULL::date, '2019-03-08'::date, 'Paperback'::text, 'read'::text),
  (136::integer, 'Rebel'::text, 'Lu, Marie'::text, '1250221706'::text, '9781250221704'::text, '1250221706'::text, 376::integer, 4.05::numeric, '2019-10-01'::date, '2020-01-06'::date, NULL::date, '2019-03-02'::date, 'Hardcover'::text, 'read'::text),
  (137::integer, 'Legend Trilogy Boxed Set'::text, 'Lu, Marie'::text, '039916667X'::text, '9780399166679'::text, '039916667X'::text, NULL::integer, 4.54::numeric, '2013-11-05'::date, NULL::date, NULL::date, '2019-03-02'::date, 'Hardcover'::text, 'read'::text),
  (138::integer, 'Every Last Word'::text, 'Stone, Tamara Ireland'::text, '1484705270'::text, '9781484705278'::text, '1484705270'::text, 358::integer, 4.2::numeric, '2015-06-16'::date, NULL::date, NULL::date, '2019-01-28'::date, 'Hardcover'::text, 'unread'::text),
  (139::integer, 'Meeting Sang: Gabriel'::text, 'Stone, C.L.'::text, NULL::text, NULL::text, 'B0DM2F59LR'::text, 47::integer, 4.35::numeric, '2019-12-20'::date, '2019-12-24'::date, '2019-12-24'::date, '2019-01-05'::date, 'ebook'::text, 'read'::text),
  (140::integer, 'Ripple'::text, 'Hubbard, Mandy'::text, '1595144234'::text, '9781595144232'::text, '1595144234'::text, 260::integer, 3.69::numeric, '2011-07-21'::date, '2018-11-06'::date, '2018-11-14'::date, '2018-11-06'::date, 'Hardcover'::text, 'read'::text),
  (141::integer, 'Grim Lovelies'::text, 'Shepherd, Megan'::text, '1328809188'::text, '9781328809186'::text, '1328809188'::text, 376::integer, 3.53::numeric, '2018-10-02'::date, NULL::date, NULL::date, '2018-10-29'::date, 'Hardcover'::text, 'unread'::text),
  (142::integer, 'Catwoman: Soulstealer'::text, 'Maas, Sarah J.'::text, '0399549692'::text, '9780399549694'::text, '0399549692'::text, 384::integer, 4.05::numeric, '2018-08-07'::date, NULL::date, '2018-10-05'::date, '2018-10-01'::date, 'Hardcover'::text, 'read'::text),
  (143::integer, 'Information Now: A Graphic Guide to Student Research'::text, 'Upson, Matt'::text, '022609569X'::text, '9780226095691'::text, '022609569X'::text, 128::integer, 4.03::numeric, '2015-10-26'::date, '2018-08-29'::date, '2018-10-10'::date, '2018-08-29'::date, 'Paperback'::text, 'read'::text),
  (144::integer, 'Breaking Ties'::text, 'Puckett, Tracie'::text, NULL::text, NULL::text, 'B00NR9XZNK'::text, 257::integer, 4.11::numeric, '2014-09-19'::date, '2018-08-13'::date, '2018-08-13'::date, '2018-08-12'::date, 'Kindle Edition'::text, 'read'::text),
  (145::integer, 'Breaking Walls'::text, 'Puckett, Tracie'::text, NULL::text, NULL::text, 'B00KKSLP7Y'::text, 183::integer, 4.09::numeric, '2014-05-27'::date, '2018-08-12'::date, '2018-08-12'::date, '2018-08-12'::date, 'Kindle Edition'::text, 'read'::text),
  (146::integer, 'Breaking Rules'::text, 'Puckett, Tracie'::text, NULL::text, NULL::text, 'B00IBLX8MC'::text, 250::integer, 3.78::numeric, '2014-02-07'::date, '2018-08-12'::date, '2018-08-12'::date, '2018-08-12'::date, 'Kindle Edition'::text, 'read'::text),
  (147::integer, 'The New Girl'::text, 'Puckett, Tracie'::text, '1466073209'::text, '9781466073203'::text, '1466073209'::text, 76::integer, 3.77::numeric, '2012-01-01'::date, NULL::date, NULL::date, '2018-08-12'::date, 'ebook'::text, 'read'::text),
  (148::integer, 'November 9'::text, 'Hoover, Colleen'::text, '1501110349'::text, '9781501110344'::text, '1501110349'::text, 310::integer, 4.09::numeric, '2015-11-10'::date, '2022-06-19'::date, '2022-06-19'::date, '2018-07-30'::date, 'Paperback'::text, 'read'::text),
  (149::integer, 'Without Merit'::text, 'Hoover, Colleen'::text, NULL::text, NULL::text, 'B01NCIBSK9'::text, 384::integer, 3.65::numeric, '2017-10-03'::date, '2022-05-09'::date, '2022-05-12'::date, '2018-07-30'::date, 'Kindle Edition'::text, 'read'::text),
  (150::integer, 'All Your Perfects'::text, 'Hoover, Colleen'::text, '1501193325'::text, '9781501193323'::text, '1501193325'::text, 305::integer, 3.98::numeric, '2018-07-17'::date, '2022-05-27'::date, '2022-05-28'::date, '2018-07-30'::date, 'Paperback'::text, 'read'::text),
  (151::integer, 'House of Earth and Blood'::text, 'Maas, Sarah J.'::text, '1635574048'::text, '9781635574043'::text, '1635574048'::text, 803::integer, 4.45::numeric, '2020-03-03'::date, NULL::date, NULL::date, '2018-07-30'::date, 'Hardcover'::text, 'read'::text),
  (152::integer, 'The Shadowhunter''s Codex'::text, 'Clare, Cassandra'::text, NULL::text, NULL::text, 'B0DT12LVF8'::text, 274::integer, 3.89::numeric, '2013-10-29'::date, NULL::date, NULL::date, '2018-07-30'::date, 'Hardcover'::text, 'read'::text),
  (153::integer, 'Tales from the Shadowhunter Academy'::text, 'Clare, Cassandra'::text, '1481443259'::text, '9781481443258'::text, '1481443259'::text, 655::integer, 4.28::numeric, '2016-11-15'::date, NULL::date, NULL::date, '2018-07-30'::date, 'Hardcover'::text, 'unread'::text),
  (154::integer, 'The Bane Chronicles'::text, 'Clare, Cassandra'::text, '1442495995'::text, '9781442495999'::text, '1442495995'::text, 507::integer, 4.08::numeric, '2014-11-11'::date, '2020-07-12'::date, '2024-09-05'::date, '2018-07-30'::date, 'Hardcover'::text, 'read'::text),
  (155::integer, 'The Mortal Instruments Boxed Set: City of Bones; City of Ashes; City of Glass'::text, 'Clare, Cassandra'::text, '1416997857'::text, '9781416997856'::text, '1416997857'::text, NULL::integer, 4.55::numeric, '2009-10-27'::date, NULL::date, NULL::date, '2018-07-30'::date, 'Hardcover'::text, 'read'::text),
  (156::integer, 'Lord of Shadows'::text, 'Clare, Cassandra'::text, '1442468408'::text, '9781442468405'::text, '1442468408'::text, 699::integer, 4.39::numeric, '2017-05-23'::date, NULL::date, NULL::date, '2018-07-30'::date, 'Hardcover'::text, 'unread'::text),
  (157::integer, 'Lady Midnight'::text, 'Clare, Cassandra'::text, '1442468351'::text, '9781442468351'::text, '1442468351'::text, 688::integer, 4.35::numeric, '2016-03-08'::date, NULL::date, NULL::date, '2018-07-30'::date, 'Hardcover'::text, 'unread'::text),
  (158::integer, 'Undeniably Fated'::text, 'Crane, Shelly'::text, NULL::text, NULL::text, 'B0DNBRN9TB'::text, NULL::integer, 4.33::numeric, NULL::date, NULL::date, NULL::date, '2018-07-28'::date, 'Kindle Edition'::text, 'unread'::text),
  (159::integer, 'Undeniably Chosen'::text, 'Crane, Shelly'::text, NULL::text, NULL::text, 'B00VFCVYAW'::text, 377::integer, 4.24::numeric, '2015-03-30'::date, NULL::date, NULL::date, '2018-07-28'::date, 'Kindle Edition'::text, 'unread'::text),
  (160::integer, 'Consequence'::text, 'Crane, Shelly'::text, NULL::text, NULL::text, NULL::text, NULL::integer, 4.34::numeric, NULL::date, NULL::date, NULL::date, '2018-07-28'::date, NULL::text, 'unread'::text),
  (161::integer, 'Independence'::text, 'Crane, Shelly'::text, '1480207217'::text, NULL::text, '1480207217'::text, 346::integer, 4.3::numeric, '2014-01-13'::date, NULL::date, NULL::date, '2018-07-28'::date, 'Kindle Edition'::text, 'unread'::text),
  (162::integer, 'Reverence'::text, 'Crane, Shelly'::text, NULL::text, NULL::text, 'B0DN3HC15T'::text, 27::integer, 4.25::numeric, NULL::date, NULL::date, NULL::date, '2018-07-28'::date, 'Kindle Edition'::text, 'unread'::text),
  (163::integer, 'Deﬁance'::text, 'Crane, Shelly'::text, NULL::text, NULL::text, 'B007IUBRW0'::text, 348::integer, 4.28::numeric, '2014-01-13'::date, NULL::date, NULL::date, '2018-07-28'::date, 'Kindle Edition'::text, 'unread'::text),
  (164::integer, 'Accordance'::text, 'Crane, Shelly'::text, NULL::text, NULL::text, 'B0DT2GFCSF'::text, 368::integer, 4.25::numeric, '2014-01-13'::date, NULL::date, NULL::date, '2018-07-28'::date, 'Kindle Edition'::text, 'unread'::text),
  (165::integer, 'City of Heavenly Fire'::text, 'Clare, Cassandra'::text, '1481426303'::text, '9781481426305'::text, '1481426303'::text, 725::integer, 4.38::numeric, '2014-05-27'::date, '2018-07-15'::date, '2018-07-27'::date, '2018-07-14'::date, 'Hardcover'::text, 'read'::text),
  (166::integer, 'Clockwork Princess'::text, 'Clare, Cassandra'::text, '141697590X'::text, '9781416975908'::text, '141697590X'::text, 568::integer, 4.55::numeric, '2013-03-19'::date, '2018-07-10'::date, '2018-07-14'::date, '2018-07-10'::date, 'Hardcover'::text, 'read'::text),
  (167::integer, 'When We Collided'::text, 'Lord, Emery'::text, '1619638452'::text, '9781619638457'::text, '1619638452'::text, 352::integer, 3.8::numeric, '2016-04-05'::date, '2018-07-10'::date, '2018-07-10'::date, '2018-07-10'::date, 'Hardcover'::text, 'read'::text),
  (168::integer, 'The Oracle Queen'::text, 'Blake, Kendare'::text, '0062748270'::text, '9780062748270'::text, '0062748270'::text, 120::integer, 3.94::numeric, '2018-04-03'::date, NULL::date, NULL::date, '2018-07-08'::date, 'Kindle Edition'::text, 'read'::text),
  (169::integer, 'The Young Queens'::text, 'Blake, Kendare'::text, '0062748262'::text, '9780062748263'::text, 'B07H536QYT'::text, NULL::integer, 3.89::numeric, '2017-12-26'::date, NULL::date, NULL::date, '2018-07-07'::date, 'Kindle Edition'::text, 'read'::text),
  (170::integer, 'Roommating'::text, 'Adams, Noelle'::text, NULL::text, NULL::text, 'B0DWV5G315'::text, 196::integer, 3.53::numeric, '2016-09-07'::date, NULL::date, NULL::date, '2018-07-02'::date, 'ebook'::text, 'read'::text),
  (171::integer, 'Queens of Fennbirn'::text, 'Blake, Kendare'::text, '0062748289'::text, '9780062748287'::text, '0062748289'::text, 232::integer, 4::numeric, '2018-04-03'::date, NULL::date, '2018-07-08'::date, '2018-07-01'::date, 'Paperback'::text, 'read'::text),
  (172::integer, 'Signiﬁcance'::text, 'Crane, Shelly'::text, NULL::text, NULL::text, 'B0DT2CWGHP'::text, 396::integer, 4.09::numeric, '2011-06-15'::date, NULL::date, NULL::date, '2018-07-01'::date, 'Kindle Edition'::text, 'read'::text),
  (173::integer, 'Loving Lauren'::text, 'Sanders, Jill'::text, NULL::text, NULL::text, 'B0DM1N7NXG'::text, 280::integer, 3.92::numeric, NULL::date, '2018-06-30'::date, '2018-06-30'::date, '2018-06-30'::date, 'ebook'::text, 'read'::text),
  (174::integer, 'Archenemies'::text, 'Meyer, Marissa'::text, '1250311446'::text, '9781250311443'::text, '1250311446'::text, 560::integer, 4.23::numeric, '2018-11-06'::date, NULL::date, NULL::date, '2018-06-27'::date, 'ebook'::text, 'unread'::text),
  (175::integer, 'One Dark Throne'::text, 'Blake, Kendare'::text, '0062690450'::text, '9780062690456'::text, '0062690450'::text, 448::integer, 4.02::numeric, '2017-09-19'::date, '2018-06-25'::date, '2018-07-07'::date, '2018-06-25'::date, 'Paperback'::text, 'read'::text),
  (176::integer, 'Three Dark Crowns'::text, 'Blake, Kendare'::text, '0062385437'::text, '9780062385437'::text, '0062385437'::text, 403::integer, 3.78::numeric, '2016-09-20'::date, '2018-06-12'::date, '2018-06-25'::date, '2018-06-12'::date, 'Hardcover'::text, 'read'::text),
  (177::integer, 'How My Summer Went Up in Flames'::text, 'Doktorski, Jennifer Salvato'::text, '1442459409'::text, '9781442459403'::text, '1442459409'::text, 307::integer, 3.81::numeric, '2013-05-07'::date, NULL::date, NULL::date, '2018-06-06'::date, 'Hardcover'::text, 'read'::text),
  (178::integer, 'T is for...'::text, 'Shelly, Piper'::text, NULL::text, NULL::text, 'B0DWVHJ26Y'::text, 399::integer, 3.95::numeric, NULL::date, NULL::date, NULL::date, '2018-06-04'::date, 'ebook'::text, 'read'::text),
  (179::integer, 'Kiss with Cherry Flavor'::text, 'Katmore, Anna'::text, NULL::text, NULL::text, 'B00MQKQTC0'::text, 205::integer, 3.94::numeric, '2014-09-26'::date, NULL::date, NULL::date, '2018-06-04'::date, 'Kindle Edition'::text, 'read'::text),
  (180::integer, 'Crazy For You'::text, 'McClean, Joanne'::text, NULL::text, NULL::text, 'B0DV72GYHD'::text, NULL::integer, NULL::numeric, NULL::date, NULL::date, NULL::date, '2018-06-04'::date, 'Unknown Binding'::text, 'unread'::text),
  (181::integer, 'Someone Like You'::text, 'McClean, Joanne'::text, NULL::text, NULL::text, 'B0DTSM9X9J'::text, NULL::integer, 3.54::numeric, '2014-07-31'::date, NULL::date, NULL::date, '2018-06-04'::date, 'Unknown Binding'::text, 'read'::text),
  (182::integer, 'Isaiah''s Story'::text, 'Kush, Kassandra'::text, '1311673113'::text, '9781311673114'::text, '1311673113'::text, NULL::integer, 4.06::numeric, '2014-12-01'::date, NULL::date, NULL::date, '2018-06-04'::date, 'ebook'::text, 'read'::text),
  (183::integer, 'The Summer I Gave Up Boys'::text, 'Kush, Kassandra'::text, '1301159808'::text, '9781301159802'::text, '1301159808'::text, 87::integer, 3.62::numeric, '2013-09-02'::date, NULL::date, NULL::date, '2018-06-04'::date, 'ebook'::text, 'read'::text),
  (184::integer, 'His Saving Grace'::text, 'Star, Jessie L.'::text, '1311782605'::text, '9781311782601'::text, '1311782605'::text, NULL::integer, 4.15::numeric, '2014-07-08'::date, NULL::date, NULL::date, '2018-06-04'::date, 'ebook'::text, 'read'::text),
  (185::integer, 'Lighthouse Charlie'::text, 'Star, Jessie L.'::text, NULL::text, NULL::text, 'B00ILM2DHC'::text, 229::integer, 4.15::numeric, '2014-02-22'::date, NULL::date, NULL::date, '2018-06-04'::date, 'Kindle Edition'::text, 'read'::text),
  (186::integer, 'So Much to Learn'::text, 'Star, Jessie L.'::text, NULL::text, NULL::text, 'B00IKXWG2O'::text, 434::integer, 3.73::numeric, '2014-02-20'::date, NULL::date, NULL::date, '2018-06-04'::date, 'Kindle Edition'::text, 'read'::text),
  (187::integer, 'It Ends with Us'::text, 'Hoover, Colleen'::text, '1668021048'::text, '9781668021040'::text, '1668021048'::text, 386::integer, 4.06::numeric, '2023-04-18'::date, '2021-10-16'::date, '2021-10-21'::date, '2018-05-11'::date, 'Kindle Edition'::text, 'read'::text),
  (188::integer, 'A Sorrow Fierce and Falling'::text, 'Cluess, Jessica'::text, '0553536001'::text, '9780553536003'::text, 'B0796DTZ5H'::text, 352::integer, 3.93::numeric, '2018-10-16'::date, NULL::date, NULL::date, '2018-05-06'::date, 'Kindle Edition'::text, 'unread'::text),
  (189::integer, 'A Poison Dark and Drowning'::text, 'Cluess, Jessica'::text, '055353596X'::text, '9780553535969'::text, 'B01N2XFBEC'::text, 383::integer, 3.94::numeric, '2017-09-20'::date, '2018-04-25'::date, '2018-05-06'::date, '2018-04-25'::date, 'Kindle Edition'::text, 'read'::text),
  (190::integer, 'School Spirits'::text, 'Hawkins, Rachel'::text, '1423148495'::text, '9781423148494'::text, '1423148495'::text, 297::integer, 3.91::numeric, '2013-05-14'::date, NULL::date, NULL::date, '2018-04-19'::date, 'Hardcover'::text, 'read'::text),
  (191::integer, 'Demonglass'::text, 'Hawkins, Rachel'::text, '1423121317'::text, '9781423121312'::text, '1423121317'::text, 359::integer, 4.08::numeric, '2011-03-22'::date, NULL::date, NULL::date, '2018-04-19'::date, 'Hardcover'::text, 'read'::text),
  (192::integer, 'A Shadow Bright and Burning'::text, 'Cluess, Jessica'::text, '0553535919'::text, '9780553535914'::text, '0553535919'::text, 416::integer, 3.73::numeric, '2016-09-20'::date, '2018-04-08'::date, '2018-04-22'::date, '2018-04-08'::date, 'Library Binding'::text, 'read'::text),
  (193::integer, 'Heartbeat'::text, 'Creech, Sharon'::text, '0060540249'::text, '9780060540241'::text, '0060540249'::text, 208::integer, 3.95::numeric, '2005-09-27'::date, NULL::date, NULL::date, '2018-04-01'::date, 'Paperback'::text, 'read'::text),
  (194::integer, 'Heart of Darkness and Selected Short Fiction'::text, 'Conrad, Joseph'::text, '1593080212'::text, '9781593080211'::text, '1593080212'::text, 261::integer, 3.77::numeric, '2003-09-01'::date, '2018-03-28'::date, '2018-04-21'::date, '2018-03-28'::date, 'Mass Market Paperback'::text, 'read'::text),
  (195::integer, 'Wildcard'::text, 'Lu, Marie'::text, '0399548017'::text, '9780399548017'::text, '0399548017'::text, 352::integer, 3.98::numeric, '2018-09-18'::date, '2019-02-25'::date, '2019-03-02'::date, '2018-03-27'::date, 'ebook'::text, 'read'::text),
  (196::integer, 'The Spies That Bind'::text, 'Carter, Ally'::text, NULL::text, NULL::text, 'B07DKX2QHR'::text, 3::integer, 3.72::numeric, '2018-06-25'::date, NULL::date, NULL::date, '2018-03-19'::date, 'Audible Audio'::text, 'unread'::text),
  (197::integer, 'Again, But Better'::text, 'Riccio, Christine'::text, '125029925X'::text, '9781250299253'::text, '125029925X'::text, 373::integer, 3.62::numeric, '2019-05-07'::date, '2019-05-09'::date, '2019-05-20'::date, '2018-02-27'::date, 'Hardcover'::text, 'read'::text),
  (198::integer, 'Scythe'::text, 'Shusterman, Neal'::text, NULL::text, NULL::text, 'B0DLSY3DQL'::text, 435::integer, 4.31::numeric, '2016-11-22'::date, '2018-02-14'::date, NULL::date, '2018-02-14'::date, 'Hardcover'::text, 'read'::text),
  (199::integer, 'Secondborn'::text, 'Bartol, Amy A.'::text, NULL::text, NULL::text, 'B0DTWP4Z93'::text, 321::integer, 3.99::numeric, '2017-08-01'::date, NULL::date, NULL::date, '2018-02-14'::date, 'Kindle Edition'::text, 'unread'::text),
  (200::integer, 'The Darkest Legacy'::text, 'Bracken, Alexandra'::text, '136802324X'::text, '9781368023245'::text, '136802324X'::text, 569::integer, 4.08::numeric, '2018-07-31'::date, NULL::date, NULL::date, '2018-02-14'::date, 'Hardcover'::text, 'unread'::text),
  (201::integer, 'Melody'::text, 'Stone, C.L.'::text, NULL::text, NULL::text, 'B0DT2CTMVV'::text, 317::integer, 3.97::numeric, '2013-07-23'::date, '2018-02-14'::date, '2018-02-14'::date, '2018-02-14'::date, 'Kindle Edition'::text, 'read'::text),
  (202::integer, 'Spice God'::text, 'Stone, C.L.'::text, NULL::text, NULL::text, NULL::text, NULL::integer, 3.9::numeric, NULL::date, '2018-02-14'::date, '2018-02-14'::date, '2018-02-14'::date, 'ebook'::text, 'read'::text),
  (203::integer, 'Frankenstein'::text, 'Shelley, Mary'::text, '1593081154'::text, NULL::text, NULL::text, 223::integer, 3.9::numeric, '2005-01-03'::date, '2018-01-28'::date, '2018-02-08'::date, '2018-01-28'::date, 'Paperback'::text, 'read'::text),
  (204::integer, 'Doctor Faustus'::text, 'Marlowe, Christopher'::text, '0451531612'::text, NULL::text, NULL::text, 241::integer, 3.8::numeric, NULL::date, '2018-01-25'::date, '2018-02-04'::date, '2018-01-25'::date, 'Mass Market Paperback'::text, 'read'::text),
  (205::integer, 'Life Before Legend'::text, 'Lu, Marie'::text, '1101622113'::text, NULL::text, NULL::text, NULL::integer, 3.9::numeric, NULL::date, NULL::date, NULL::date, '2018-01-13'::date, 'Kindle Edition'::text, 'read'::text),
  (206::integer, 'Warcross'::text, 'Lu, Marie'::text, '0399547967'::text, NULL::text, NULL::text, 353::integer, 4.1::numeric, NULL::date, '2018-01-03'::date, '2018-01-13'::date, '2018-01-03'::date, 'Hardcover'::text, 'read'::text),
  (207::integer, 'A Short History of the Girl Next Door'::text, 'Reck, Jared'::text, '1524716073'::text, NULL::text, NULL::text, 272::integer, 3.8::numeric, NULL::date, '2017-12-27'::date, '2018-01-14'::date, '2017-12-27'::date, 'Hardcover'::text, 'read'::text),
  (208::integer, 'This Is Where It Ends'::text, 'Nijkamp, Marieke'::text, '149262246X'::text, NULL::text, NULL::text, 288::integer, 3.6::numeric, NULL::date, '2017-12-25'::date, '2017-12-26'::date, '2017-12-25'::date, 'Hardcover'::text, 'read'::text),
  (209::integer, 'Macbeth'::text, 'Shakespeare William'::text, NULL::text, NULL::text, NULL::text, 249::integer, 3.8::numeric, NULL::date, '2017-12-11'::date, '2017-12-13'::date, '2017-12-11'::date, 'Mass Market Paperback'::text, 'read'::text),
  (210::integer, 'Silent Night'::text, 'Preston, Natasha'::text, NULL::text, NULL::text, 'B00R53XM4Q'::text, 27::integer, 4.1::numeric, NULL::date, NULL::date, NULL::date, '2017-11-27'::date, 'Kindle Edition'::text, 'read'::text),
  (211::integer, 'Broken Silence'::text, 'Preston, Natasha'::text, NULL::text, NULL::text, 'B0DTS15TVB'::text, 251::integer, 4.1::numeric, NULL::date, NULL::date, NULL::date, '2017-11-27'::date, 'Kindle Edition'::text, 'read'::text),
  (212::integer, 'Silence'::text, 'Preston, Natasha'::text, '1496153677'::text, NULL::text, NULL::text, 246::integer, 3.9::numeric, NULL::date, NULL::date, NULL::date, '2017-11-27'::date, 'Paperback'::text, 'read'::text),
  (213::integer, 'An Abundance of Katherines'::text, 'Green, John'::text, '0525476881'::text, NULL::text, NULL::text, 229::integer, 3.5::numeric, NULL::date, NULL::date, NULL::date, '2017-11-21'::date, 'Hardcover'::text, 'unread'::text),
  (214::integer, 'Fantastic Beasts and Where to Find Them'::text, 'Scamander, Newt'::text, '0439321603'::text, NULL::text, NULL::text, 128::integer, 3.9::numeric, NULL::date, NULL::date, NULL::date, '2017-11-21'::date, 'Hardcover'::text, 'read'::text),
  (215::integer, 'How the Grinch Stole Christmas!'::text, 'Dr. Seuss'::text, '0007173040'::text, NULL::text, NULL::text, 64::integer, 4.3::numeric, NULL::date, NULL::date, NULL::date, '2017-11-21'::date, 'Hardcover'::text, 'read'::text),
  (216::integer, 'The Merry Adventures of Robin Hood'::text, 'Pyle, Howard'::text, '1595406557'::text, NULL::text, NULL::text, 398::integer, 4::numeric, NULL::date, NULL::date, NULL::date, '2017-11-21'::date, 'Paperback'::text, 'read'::text),
  (217::integer, 'Narrative of the Life of Frederick Douglass'::text, 'Douglass, Frederick'::text, '1580495761'::text, NULL::text, NULL::text, 158::integer, 4.1::numeric, NULL::date, NULL::date, NULL::date, '2017-11-21'::date, 'Paperback'::text, 'read'::text),
  (218::integer, 'Pippi Longstocking'::text, 'Lindgren, Astrid'::text, '0142402494'::text, NULL::text, NULL::text, 160::integer, 4.1::numeric, '2005-04-02'::date, NULL::date, NULL::date, '2017-11-21'::date, 'Mass Market Paperback'::text, 'read'::text),
  (219::integer, 'The Tell-Tale Heart'::text, 'Poe, Edgar Allan'::text, '0871917726'::text, NULL::text, NULL::text, 31::integer, 4.2::numeric, NULL::date, NULL::date, NULL::date, '2017-11-21'::date, 'Library Binding'::text, 'read'::text),
  (220::integer, 'Animal Farm'::text, 'Orwell, George'::text, NULL::text, NULL::text, NULL::text, 129::integer, 4::numeric, NULL::date, NULL::date, NULL::date, '2017-11-21'::date, 'Paperback'::text, 'read'::text),
  (221::integer, 'Harry Potter and the Prisoner of Azkaban'::text, 'Rowling, J.K.'::text, '043965548X'::text, NULL::text, NULL::text, 547::integer, 4.5::numeric, NULL::date, NULL::date, NULL::date, '2017-11-21'::date, 'Mass Market Paperback'::text, 'read'::text),
  (222::integer, 'Of Mice and Men'::text, 'Steinbeck, John'::text, '0142000671'::text, NULL::text, NULL::text, 107::integer, 3.9::numeric, NULL::date, NULL::date, NULL::date, '2017-11-21'::date, 'Paperback'::text, 'read'::text),
  (223::integer, 'Harry Potter and the Chamber of Secrets'::text, 'Rowling, J.K.'::text, NULL::text, NULL::text, 'B00ES27LCQ'::text, 341::integer, 4.4::numeric, NULL::date, NULL::date, NULL::date, '2017-11-21'::date, 'Hardcover'::text, 'read'::text),
  (224::integer, 'The Tale of Peter Rabbit'::text, 'Potter, Beatrix'::text, '0723247706'::text, NULL::text, NULL::text, 72::integer, 4.2::numeric, NULL::date, NULL::date, NULL::date, '2017-11-21'::date, 'Paperback'::text, 'read'::text),
  (225::integer, 'The Cask of Amontillado'::text, 'Poe, Edgar Allan'::text, '1594561869'::text, NULL::text, NULL::text, 24::integer, 4::numeric, NULL::date, NULL::date, NULL::date, '2017-11-21'::date, 'Paperback'::text, 'read'::text),
  (226::integer, 'Green Eggs and Ham'::text, 'Dr. Seuss'::text, '0394800168'::text, NULL::text, NULL::text, 64::integer, 4.3::numeric, NULL::date, NULL::date, NULL::date, '2017-11-21'::date, 'Hardcover'::text, 'read'::text),
  (227::integer, 'Bridge to Terabithia'::text, 'Paterson, Katherine'::text, '0439366771'::text, NULL::text, NULL::text, 128::integer, 4::numeric, NULL::date, NULL::date, NULL::date, '2017-11-21'::date, 'Paperback'::text, 'read'::text),
  (228::integer, 'The Oedipus Cycle: Oedipus Rex, Oedipus at Colonus, Antigone'::text, 'Sophocles'::text, NULL::text, NULL::text, NULL::text, 259::integer, 4::numeric, NULL::date, NULL::date, NULL::date, '2017-11-21'::date, 'Paperback'::text, 'read'::text),
  (229::integer, 'Mary Poppins'::text, 'Travers, P.L.'::text, '0152058109'::text, NULL::text, NULL::text, 209::integer, 4::numeric, NULL::date, NULL::date, NULL::date, '2017-11-21'::date, 'Hardcover'::text, 'read'::text),
  (230::integer, 'Medea'::text, 'Euripides'::text, '0486275485'::text, NULL::text, NULL::text, 59::integer, 3.9::numeric, '1993-04-01'::date, NULL::date, NULL::date, '2017-11-21'::date, 'Paperback'::text, 'read'::text),
  (231::integer, 'The Gift of the Magi'::text, 'Henry, O.'::text, '141693586X'::text, NULL::text, NULL::text, 26::integer, 4.1::numeric, NULL::date, NULL::date, NULL::date, '2017-11-21'::date, 'Hardcover'::text, 'read'::text),
  (232::integer, 'Sir Gawain and the Green Knight'::text, 'Gawain Poet'::text, '0451528182'::text, NULL::text, NULL::text, 144::integer, 3.7::numeric, NULL::date, NULL::date, NULL::date, '2017-11-21'::date, 'Mass Market Paperback'::text, 'read'::text),
  (233::integer, 'Cyrano de Bergerac'::text, 'Rostand, Edmond'::text, '0451528921'::text, NULL::text, NULL::text, 240::integer, 4::numeric, NULL::date, NULL::date, NULL::date, '2017-11-21'::date, 'Mass Market Paperback'::text, 'read'::text),
  (234::integer, 'Nicholas Nickleby'::text, 'Dickens, Charles'::text, '0140435123'::text, NULL::text, NULL::text, 817::integer, 3.9::numeric, NULL::date, NULL::date, NULL::date, '2017-11-21'::date, 'Paperback'::text, 'read'::text),
  (235::integer, 'The Giving Tree'::text, 'Silverstein, Shel'::text, '0060256656'::text, NULL::text, NULL::text, 64::integer, 4.3::numeric, NULL::date, NULL::date, NULL::date, '2017-11-21'::date, 'Hardcover'::text, 'read'::text),
  (236::integer, 'The Last Battle'::text, 'Lewis, C.S.'::text, '0007202326'::text, NULL::text, NULL::text, 288::integer, 4::numeric, NULL::date, NULL::date, NULL::date, '2017-11-21'::date, 'Paperback'::text, 'read'::text),
  (237::integer, 'The Legend of Sleepy Hollow'::text, 'Irving, Washington'::text, '0809594080'::text, NULL::text, NULL::text, 108::integer, 3.7::numeric, NULL::date, NULL::date, NULL::date, '2017-11-21'::date, 'Paperback'::text, 'read'::text),
  (238::integer, 'The Silver Chair'::text, 'Lewis, C.S.'::text, NULL::text, NULL::text, 'B0DSZV2JVZ'::text, 243::integer, 3.9::numeric, NULL::date, NULL::date, NULL::date, '2017-11-21'::date, 'Paperback'::text, 'read'::text),
  (239::integer, 'The Last of the Mohicans'::text, 'Cooper, James Fenimore'::text, '0553213296'::text, NULL::text, NULL::text, 410::integer, 3.7::numeric, NULL::date, NULL::date, NULL::date, '2017-11-21'::date, 'Paperback'::text, 'read'::text),
  (240::integer, 'The Horse and His Boy'::text, 'Lewis, C.S.'::text, '0439861365'::text, NULL::text, NULL::text, 224::integer, 3.9::numeric, NULL::date, NULL::date, NULL::date, '2017-11-21'::date, 'Paperback'::text, 'read'::text),
  (241::integer, 'Charlie and the Chocolate Factory'::text, 'Dahl, Roald'::text, '0142403881'::text, NULL::text, NULL::text, 176::integer, 4.1::numeric, NULL::date, NULL::date, NULL::date, '2017-11-21'::date, 'Paperback'::text, 'read'::text),
  (242::integer, 'The Voyage of the Dawn Treader'::text, 'Lewis, C.S.'::text, '006112527X'::text, NULL::text, NULL::text, 248::integer, 4::numeric, NULL::date, NULL::date, NULL::date, '2017-11-21'::date, 'Hardcover'::text, 'read'::text),
  (243::integer, 'Prince Caspian'::text, 'Lewis, C.S.'::text, '000720230X'::text, NULL::text, NULL::text, 240::integer, 3.9::numeric, NULL::date, NULL::date, NULL::date, '2017-11-21'::date, 'Hardcover'::text, 'read'::text),
  (244::integer, 'Aesop’s Fables'::text, 'Aesop'::text, '0192840509'::text, NULL::text, NULL::text, 352::integer, 4::numeric, '2003-04-01'::date, NULL::date, NULL::date, '2017-11-21'::date, 'Paperback'::text, 'read'::text),
  (245::integer, 'The Prince and the Pauper'::text, 'Twain, Mark'::text, '0451528352'::text, NULL::text, NULL::text, 240::integer, 3.8::numeric, NULL::date, NULL::date, NULL::date, '2017-11-21'::date, 'Paperback'::text, 'read'::text),
  (246::integer, 'The Complete Grimm''s Fairy Tales'::text, 'Grimm, Jacob'::text, NULL::text, NULL::text, NULL::text, 880::integer, 4.2::numeric, NULL::date, NULL::date, NULL::date, '2017-11-21'::date, 'Paperback'::text, 'read'::text),
  (247::integer, 'The Magician’s Nephew'::text, 'Lewis, C.S.'::text, '0060764902'::text, NULL::text, NULL::text, 221::integer, 4::numeric, NULL::date, NULL::date, NULL::date, '2017-11-21'::date, 'Mass Market Paperback'::text, 'read'::text),
  (248::integer, 'Things Fall Apart'::text, 'Achebe, Chinua'::text, NULL::text, NULL::text, 'B0DSZL6M5S'::text, 215::integer, 3.7::numeric, NULL::date, NULL::date, NULL::date, '2017-11-21'::date, 'Paperback'::text, 'read'::text),
  (249::integer, 'The Invisible Man'::text, 'Wells, H.G.'::text, '0451528522'::text, NULL::text, NULL::text, 192::integer, 3.6::numeric, NULL::date, NULL::date, NULL::date, '2017-11-21'::date, 'Mass Market Paperback'::text, 'read'::text),
  (250::integer, 'The Chronicles of Narnia'::text, 'Lewis, C.S.'::text, '0066238501'::text, NULL::text, NULL::text, 767::integer, 4.2::numeric, NULL::date, NULL::date, NULL::date, '2017-11-21'::date, 'Paperback'::text, 'read'::text),
  (251::integer, 'Journey to the Center of the Earth'::text, 'Verne, Jules'::text, '0553213970'::text, NULL::text, NULL::text, 240::integer, 3.8::numeric, NULL::date, NULL::date, NULL::date, '2017-11-21'::date, 'Mass Market Paperback'::text, 'read'::text),
  (252::integer, 'The Scarlet Pimpernel'::text, 'Orczy, Emmuska'::text, '1576469239'::text, NULL::text, NULL::text, 182::integer, 4::numeric, '2005-02-02'::date, NULL::date, NULL::date, '2017-11-21'::date, 'Paperback'::text, 'read'::text),
  (253::integer, 'The Pearl'::text, 'Steinbeck, John'::text, '0142000698'::text, NULL::text, NULL::text, 96::integer, 3.6::numeric, NULL::date, NULL::date, NULL::date, '2017-11-21'::date, 'Paperback'::text, 'read'::text),
  (254::integer, 'Black Beauty'::text, 'Sewell, Anna'::text, '0439228905'::text, NULL::text, NULL::text, 245::integer, 4::numeric, NULL::date, NULL::date, NULL::date, '2017-11-21'::date, 'Mass Market Paperback'::text, 'read'::text),
  (255::integer, 'A Wrinkle in Time'::text, 'L''Engle, Madeleine'::text, '1250153271'::text, NULL::text, NULL::text, 218::integer, 3.9::numeric, NULL::date, NULL::date, NULL::date, '2017-11-21'::date, 'Paperback'::text, 'read'::text),
  (256::integer, 'Julius Caesar'::text, 'Shakespeare William'::text, NULL::text, NULL::text, NULL::text, 175::integer, 3.7::numeric, '2002-10-01'::date, NULL::date, NULL::date, '2017-11-21'::date, 'Paperback'::text, 'read'::text),
  (257::integer, 'The Hound of the Baskervilles'::text, 'Doyle, Arthur Conan'::text, NULL::text, NULL::text, NULL::text, 256::integer, 4.1::numeric, NULL::date, NULL::date, NULL::date, '2017-11-21'::date, 'Mass Market Paperback'::text, 'read'::text),
  (258::integer, 'The Hunchback of Notre-Dame'::text, 'Hugo, Victor'::text, '0451527887'::text, NULL::text, NULL::text, 510::integer, 4::numeric, NULL::date, NULL::date, NULL::date, '2017-11-21'::date, 'Paperback'::text, 'read'::text),
  (259::integer, 'Much Ado About Nothing'::text, 'Shakespeare William'::text, NULL::text, NULL::text, 'B0DSZLYTS1'::text, 249::integer, 4::numeric, NULL::date, NULL::date, NULL::date, '2017-11-21'::date, 'Paperback'::text, 'read'::text),
  (260::integer, 'The Call of the Wild'::text, 'London, Jack'::text, NULL::text, NULL::text, '0439227143'::text, 172::integer, 3.9::numeric, NULL::date, NULL::date, NULL::date, '2017-11-21'::date, 'Mass Market Paperback'::text, 'read'::text),
  (261::integer, 'Charlotte’s Web'::text, 'White, E.B.'::text, '0064410935'::text, NULL::text, NULL::text, 184::integer, 4.2::numeric, NULL::date, NULL::date, NULL::date, '2017-11-21'::date, 'Paperback'::text, 'read'::text),
  (262::integer, 'The Crucible'::text, 'Miller, Arthur'::text, '0142437336'::text, NULL::text, NULL::text, 143::integer, 3.6::numeric, NULL::date, NULL::date, NULL::date, '2017-11-21'::date, 'Paperback'::text, 'read'::text),
  (263::integer, 'Alice in Wonderland'::text, 'Carruth, Jane'::text, '0517223627'::text, NULL::text, NULL::text, 96::integer, 4::numeric, NULL::date, NULL::date, NULL::date, '2017-11-21'::date, 'Hardcover'::text, 'read'::text),
  (264::integer, 'Peter Pan'::text, 'Barrie, J.M.'::text, '0805072454'::text, NULL::text, NULL::text, 155::integer, 4::numeric, NULL::date, NULL::date, NULL::date, '2017-11-21'::date, 'Hardcover'::text, 'read'::text),
  (265::integer, 'Dr. Jekyll and Mr. Hyde'::text, 'Stevenson, Robert Louis'::text, '0451528956'::text, NULL::text, NULL::text, 139::integer, 3.8::numeric, NULL::date, NULL::date, NULL::date, '2017-11-21'::date, 'Mass Market Paperback'::text, 'read'::text),
  (266::integer, 'The Scarlet Letter'::text, 'Hawthorne, Nathaniel'::text, '0142437263'::text, NULL::text, NULL::text, 279::integer, 3.4::numeric, NULL::date, NULL::date, NULL::date, '2017-11-21'::date, 'Paperback'::text, 'read'::text),
  (267::integer, 'The Adventures of Huckleberry Finn'::text, 'Twain, Mark'::text, '0142437174'::text, NULL::text, NULL::text, 327::integer, 3.8::numeric, NULL::date, NULL::date, NULL::date, '2017-11-21'::date, 'Paperback'::text, 'read'::text),
  (268::integer, 'The Hunger Games'::text, 'Collins, Suzanne'::text, '0439023483'::text, NULL::text, NULL::text, 374::integer, 4.3::numeric, NULL::date, NULL::date, NULL::date, '2017-11-21'::date, 'Hardcover'::text, 'read'::text),
  (269::integer, 'Crewel'::text, 'Albin, Gennifer'::text, '125003423X'::text, NULL::text, NULL::text, 357::integer, 3.7::numeric, NULL::date, NULL::date, NULL::date, '2017-11-18'::date, 'Paperback'::text, 'unread'::text),
  (270::integer, 'Meeting Sang: Nathan'::text, 'Stone, C.L.'::text, NULL::text, NULL::text, NULL::text, NULL::integer, 4.3::numeric, NULL::date, '2019-05-27'::date, '2019-05-27'::date, '2017-11-11'::date, 'Unknown Binding'::text, 'read'::text),
  (271::integer, 'The Knowledge of the Holy'::text, 'Tozer, A.W.'::text, '0060684127'::text, NULL::text, NULL::text, 117::integer, 4.4::numeric, NULL::date, '2017-11-06'::date, '2017-11-18'::date, '2017-11-06'::date, 'Paperback'::text, 'read'::text),
  (272::integer, 'Not If I Save You First'::text, 'Carter, Ally'::text, '1338134140'::text, NULL::text, NULL::text, 297::integer, 3.8::numeric, NULL::date, '2018-03-29'::date, '2018-03-29'::date, '2017-11-03'::date, 'Hardcover'::text, 'read'::text),
  (273::integer, 'Silas Marner'::text, 'Eliot, George'::text, NULL::text, NULL::text, NULL::text, 262::integer, 3.7::numeric, NULL::date, NULL::date, NULL::date, '2017-11-01'::date, 'Paperback'::text, 'read'::text),
  (274::integer, 'Pride and Prejudice'::text, 'Austen, Jane'::text, NULL::text, NULL::text, 'B0DSZX55BV'::text, 402::integer, 4.3::numeric, NULL::date, '2017-10-27'::date, '2017-11-18'::date, '2017-10-27'::date, 'Paperback'::text, 'read'::text),
  (275::integer, 'This Heart of Mine'::text, 'Hunter, C.C.'::text, '1250131650'::text, NULL::text, NULL::text, 384::integer, 4::numeric, NULL::date, NULL::date, NULL::date, '2017-10-20'::date, 'Hardcover'::text, 'unread'::text),
  (276::integer, 'Meeting Sang: Silas'::text, 'Stone, C.L.'::text, NULL::text, NULL::text, NULL::text, NULL::integer, 4.2::numeric, NULL::date, NULL::date, NULL::date, '2017-10-13'::date, 'ebook'::text, 'read'::text),
  (277::integer, 'Untitled'::text, 'Carlton, Kat'::text, NULL::text, NULL::text, NULL::text, NULL::integer, NULL::numeric, NULL::date, NULL::date, NULL::date, '2017-10-08'::date, 'Unknown Binding'::text, 'unread'::text),
  (278::integer, 'The Pilgram''s Progress'::text, 'Bunyan, John'::text, '1500229148'::text, NULL::text, NULL::text, 348::integer, 4::numeric, NULL::date, '2017-09-17'::date, '2017-09-21'::date, '2017-09-17'::date, 'Paperback'::text, 'read'::text),
  (279::integer, 'Two-Way Street'::text, 'Barnholdt, Lauren'::text, NULL::text, NULL::text, NULL::text, 288::integer, 3.7::numeric, NULL::date, NULL::date, NULL::date, '2017-09-02'::date, 'Paperback'::text, 'read'::text),
  (280::integer, 'Throne of Glass Collection'::text, 'Maas, Sarah J.'::text, '3200328290'::text, NULL::text, NULL::text, NULL::integer, 4.6::numeric, NULL::date, NULL::date, NULL::date, '2017-08-31'::date, 'Paperback'::text, 'read'::text),
  (281::integer, 'Beowulf: The Oldest English Epic'::text, 'Unknown'::text, '0195024354'::text, NULL::text, NULL::text, NULL::integer, NULL::numeric, '1978-10-01'::date, '2017-08-30'::date, '2017-09-25'::date, '2017-08-30'::date, 'Paperback'::text, 'read'::text),
  (282::integer, 'Jared''s Quest'::text, 'Hahn, Chanda'::text, NULL::text, NULL::text, 'B0DLT6WKPP'::text, 40::integer, 4::numeric, NULL::date, NULL::date, NULL::date, '2017-08-22'::date, 'ebook'::text, 'read'::text),
  (283::integer, 'Reign'::text, 'Hahn, Chanda'::text, '099610481X'::text, NULL::text, NULL::text, 315::integer, 4.3::numeric, NULL::date, NULL::date, NULL::date, '2017-08-22'::date, 'ebook'::text, 'read'::text),
  (284::integer, 'Fable'::text, 'Hahn, Chanda'::text, '1301123579'::text, NULL::text, NULL::text, 302::integer, 4.2::numeric, NULL::date, NULL::date, NULL::date, '2017-08-22'::date, 'Kindle Edition'::text, 'read'::text),
  (285::integer, 'UnEnchanted'::text, 'Hahn, Chanda'::text, NULL::text, NULL::text, 'B0DSZYP73N'::text, 235::integer, 3.9::numeric, NULL::date, NULL::date, NULL::date, '2017-08-22'::date, 'Kindle Edition'::text, 'read'::text),
  (286::integer, 'Finally Again'::text, 'Dawson, Zoe'::text, '0990907538'::text, NULL::text, NULL::text, NULL::integer, 3.9::numeric, NULL::date, NULL::date, NULL::date, '2017-08-22'::date, 'Kindle Edition'::text, 'unread'::text),
  (287::integer, 'Mark Me'::text, 'Dawson, Zoe'::text, '0990907554'::text, NULL::text, NULL::text, 81::integer, 4::numeric, NULL::date, NULL::date, NULL::date, '2017-08-22'::date, 'Kindle Edition'::text, 'unread'::text),
  (288::integer, 'Beauty Shot'::text, 'Dawson, Zoe'::text, '0990907546'::text, NULL::text, NULL::text, 143::integer, 4::numeric, NULL::date, NULL::date, NULL::date, '2017-08-22'::date, 'Kindle Edition'::text, 'unread'::text),
  (289::integer, 'Sheltering Lawson'::text, 'Dawson, Zoe'::text, '0997196726'::text, NULL::text, NULL::text, 219::integer, 4.5::numeric, NULL::date, NULL::date, NULL::date, '2017-08-22'::date, 'Kindle Edition'::text, 'unread'::text),
  (290::integer, 'Illegal Motions'::text, 'Dawson, Zoe'::text, NULL::text, NULL::text, 'B0DM18698C'::text, NULL::integer, NULL::numeric, NULL::date, NULL::date, NULL::date, '2017-08-22'::date, 'ebook'::text, 'unread'::text),
  (291::integer, 'Handling Skylar'::text, 'Dawson, Zoe'::text, '0997196718'::text, NULL::text, NULL::text, 233::integer, 4.3::numeric, NULL::date, NULL::date, NULL::date, '2017-08-22'::date, 'Kindle Edition'::text, 'unread'::text),
  (292::integer, 'Resisting Samantha'::text, 'Dawson, Zoe'::text, NULL::text, NULL::text, NULL::text, NULL::integer, NULL::numeric, NULL::date, NULL::date, NULL::date, '2017-08-22'::date, 'ebook'::text, 'unread'::text),
  (293::integer, 'A Perfect Question'::text, 'Dawson, Zoe'::text, '0986153516'::text, NULL::text, NULL::text, 77::integer, 4.4::numeric, NULL::date, '2018-02-23'::date, '2018-02-23'::date, '2017-08-22'::date, 'Kindle Edition'::text, 'read'::text),
  (294::integer, 'A Perfect Holiday'::text, 'Dawson, Zoe'::text, '0986153508'::text, NULL::text, NULL::text, 82::integer, 4.2::numeric, NULL::date, '2017-11-22'::date, '2017-11-26'::date, '2017-08-22'::date, 'Kindle Edition'::text, 'read'::text),
  (295::integer, 'A Perfect Wedding'::text, 'Dawson, Zoe'::text, '0990907562'::text, NULL::text, NULL::text, 120::integer, 4.2::numeric, NULL::date, '2017-08-22'::date, '2017-08-25'::date, '2017-08-22'::date, 'Kindle Edition'::text, 'read'::text),
  (296::integer, 'A Perfect Dilemma'::text, 'Dawson, Zoe'::text, '0991351584'::text, NULL::text, NULL::text, 382::integer, 4.1::numeric, NULL::date, NULL::date, NULL::date, '2017-08-22'::date, 'Kindle Edition'::text, 'read'::text),
  (297::integer, 'A Perfect Mistake'::text, 'Dawson, Zoe'::text, '0988418894'::text, NULL::text, NULL::text, 252::integer, 4::numeric, NULL::date, NULL::date, NULL::date, '2017-08-22'::date, 'Kindle Edition'::text, 'read'::text),
  (298::integer, 'A Perfect Mess'::text, 'Dawson, Zoe'::text, '0988418835'::text, NULL::text, NULL::text, NULL::integer, 3.7::numeric, NULL::date, NULL::date, NULL::date, '2017-08-22'::date, 'Kindle Edition'::text, 'read'::text),
  (299::integer, 'Fighting Back'::text, 'Hunter, C.C.'::text, '0991020669'::text, NULL::text, NULL::text, 96::integer, 4.1::numeric, NULL::date, '2019-08-19'::date, '2019-08-20'::date, '2017-08-22'::date, 'ebook'::text, 'read'::text),
  (300::integer, 'Renegades (Renegades, #1'::text, NULL::text, '1250044669'::text, NULL::text, NULL::text, 552::integer, 4.1::numeric, NULL::date, NULL::date, NULL::date, '2017-08-22'::date, 'Hardcover'::text, 'unread'::text),
  (301::integer, 'The Little Android'::text, 'Meyer, Marissa'::text, NULL::text, NULL::text, 'B0DLT7JW32'::text, 35::integer, 3.8::numeric, NULL::date, NULL::date, NULL::date, '2017-08-22'::date, 'ebook'::text, 'read'::text),
  (302::integer, 'A Court of Frost and Starlight'::text, 'Maas, Sarah J.'::text, '168119631X'::text, '9781681196312'::text, '168119631X'::text, 229::integer, 3.7::numeric, NULL::date, NULL::date, '2018-05-19'::date, '2017-08-22'::date, 'Hardcover'::text, 'read'::text),
  (303::integer, 'Obsidio'::text, 'Kaufman, Amie'::text, '055349919X'::text, '9780553499193'::text, '055349919X'::text, 618::integer, 4.4::numeric, NULL::date, NULL::date, '2018-06-29'::date, '2017-08-22'::date, 'Hardcover'::text, 'read'::text),
  (304::integer, 'A Map for Wrecked Girls'::text, 'Taylor, Jessica'::text, '0735228116'::text, '9780735228115'::text, '0735228116'::text, 368::integer, 3.6::numeric, NULL::date, NULL::date, NULL::date, '2017-08-22'::date, 'Hardcover'::text, 'unread'::text),
  (305::integer, 'Freakonomics: A Rogue Economist Explores the Hidden Side of Everything'::text, 'Levitt, Steven D.'::text, '0060731338'::text, '9780060731335'::text, '0060731338'::text, 315::integer, 4::numeric, NULL::date, NULL::date, NULL::date, '2017-08-21'::date, 'Paperback'::text, 'unread'::text),
  (306::integer, 'Spectacular Sins: And Their Global Purpose in the Glory of Christ'::text, 'Piper, John'::text, '1433536250'::text, '9781433536250'::text, '1433536250'::text, 128::integer, 4.3::numeric, NULL::date, NULL::date, '2017-08-20'::date, '2017-08-20'::date, 'Paperback'::text, 'read'::text),
  (307::integer, 'How Democratic Is the American Constitution?'::text, 'Dahl, Robert A.'::text, '0300095244'::text, '9780300095241'::text, '0300095244'::text, 240::integer, 3.7::numeric, '2003-12-01'::date, NULL::date, '2018-01-22'::date, '2017-08-09'::date, 'Paperback'::text, 'read'::text),
  (308::integer, 'The Heavenly Man: The Remarkable True Story of Chinese Christian Brother Yun'::text, 'Yun, Brother'::text, '082546207X'::text, '9780825462078'::text, '082546207X'::text, 351::integer, 4.3::numeric, '2002-12-23'::date, NULL::date, '2017-08-20'::date, '2017-08-09'::date, 'Paperback'::text, 'read'::text),
  (309::integer, 'Ivanhoe'::text, 'Scott, Walter'::text, '1853262021'::text, '9781853262029'::text, '1853262021'::text, 464::integer, 3.7::numeric, NULL::date, NULL::date, '2017-08-15'::date, '2017-08-07'::date, 'Paperback'::text, 'read'::text),
  (310::integer, 'The Grift of f the Magi'::text, 'Carter, Ally'::text, '1620512572'::text, '9781620512579'::text, 'B01M6CB3Y1'::text, 105::integer, 4.3::numeric, NULL::date, NULL::date, NULL::date, '2017-08-02'::date, 'Kindle Edition'::text, 'unread'::text),
  (311::integer, 'City of Lost Souls'::text, 'Clare, Cassandra'::text, '1442416866'::text, '9781442416864'::text, '1442416866'::text, 535::integer, 4.2::numeric, NULL::date, NULL::date, '2017-12-10'::date, '2017-08-01'::date, 'Hardcover'::text, 'read'::text),
  (312::integer, 'The Bird and the Beetle: The Academy Ghost Bird and Scarab Beetle Series Starters'::text, 'Stone, C.L.'::text, NULL::text, NULL::text, 'B00YAHX1WS'::text, 465::integer, 4.4::numeric, NULL::date, NULL::date, NULL::date, '2017-08-01'::date, 'Kindle Edition'::text, 'unread'::text),
  (313::integer, 'Ghost Bird II: The Academy Omnibus Part 2: Books Five - Eight'::text, 'Stone, C.L.'::text, NULL::text, NULL::text, 'B01J24PK4A'::text, NULL::integer, NULL::numeric, NULL::date, NULL::date, NULL::date, '2017-08-01'::date, 'Kindle Edition'::text, 'unread'::text),
  (314::integer, 'Clockwork Prince'::text, 'Clare, Cassandra'::text, '1416975888'::text, '9781416975885'::text, '1416975888'::text, 502::integer, 4.4::numeric, NULL::date, NULL::date, NULL::date, '2017-07-26'::date, 'Hardcover'::text, 'unread'::text),
  (315::integer, 'City of Fallen Angels'::text, 'Clare, Cassandra'::text, '1442403551'::text, '9781442403550'::text, '1442403551'::text, 424::integer, 4::numeric, NULL::date, NULL::date, '2017-07-26'::date, '2017-07-23'::date, 'Paperback'::text, 'read'::text),
  (316::integer, 'Tempest'::text, 'Stone, C.L.'::text, NULL::text, NULL::text, 'B07XH4ZK28'::text, 331::integer, 4::numeric, NULL::date, NULL::date, NULL::date, '2017-07-20'::date, 'Kindle Edition'::text, 'unread'::text),
  (317::integer, 'A Court of Forgotten Melody'::text, 'Maas, Sarah J.'::text, NULL::text, '9798260200568'::text, 'B0GRBS9WVX'::text, 896::integer, 4.4::numeric, NULL::date, NULL::date, NULL::date, '2017-07-14'::date, 'Hardcover'::text, 'unread'::text),
  (318::integer, 'World of Throne of Glass, The'::text, 'Maas, Sarah J.'::text, '168119578X'::text, '9781681195780'::text, '168119578X'::text, 420::integer, 4.4::numeric, NULL::date, NULL::date, NULL::date, '2017-07-14'::date, 'Hardcover'::text, 'unread'::text),
  (319::integer, 'Twilight of the Gods'::text, 'Maas, Sarah J.'::text, NULL::text, NULL::text, NULL::text, NULL::integer, NULL::numeric, NULL::date, NULL::date, NULL::date, '2017-07-14'::date, NULL::text, 'unread'::text),
  (320::integer, 'Untitled Novella'::text, 'Maas, Sarah J.'::text, NULL::text, NULL::text, NULL::text, NULL::integer, NULL::numeric, NULL::date, NULL::date, NULL::date, '2017-07-14'::date, NULL::text, 'unread'::text),
  (321::integer, 'A Court of Splintered Harmony'::text, 'Maas, Sarah J.'::text, '1639739130'::text, '9781639739134'::text, '1639739130'::text, 297::integer, 3.7::numeric, NULL::date, NULL::date, '2026-11-11'::date, '2017-07-14'::date, 'Hardcover'::text, 'read'::text),
  (322::integer, 'A  Court of Silver Flames'::text, 'Maas, Sarah J.'::text, '1526602318'::text, '9781526602312'::text, '1526602318'::text, 757::integer, 4.4::numeric, NULL::date, NULL::date, '2021-04-10'::date, '2017-07-14'::date, 'Hardcover'::text, 'read'::text),
  (323::integer, 'City of Glass'::text, 'Clare, Cassandra'::text, '1416914307'::text, '9781416914303'::text, '1416914307'::text, 541::integer, 4.2::numeric, NULL::date, NULL::date, '2017-07-15'::date, '2017-07-14'::date, 'Hardcover'::text, 'read'::text),
  (324::integer, 'City of Ashes'::text, 'Clare, Cassandra'::text, '1416914293'::text, '9781416914297'::text, '1416914293'::text, 453::integer, 4.1::numeric, NULL::date, NULL::date, '2017-07-13'::date, '2017-07-08'::date, 'Hardcover'::text, 'read'::text),
  (325::integer, 'A Court of Wings and Ruin'::text, 'Maas, Sarah J.'::text, '1619634481'::text, '9781619634480'::text, '1619634481'::text, 705::integer, 4.4::numeric, NULL::date, NULL::date, NULL::date, '2017-06-30'::date, 'Hardcover'::text, 'unread'::text),
  (326::integer, 'The Assassin and the Healer'::text, 'Maas, Sarah J.'::text, NULL::text, NULL::text, 'B0DLTBJTDC'::text, 40::integer, 4.1::numeric, NULL::date, NULL::date, NULL::date, '2017-06-28'::date, 'ebook'::text, 'unread'::text),
  (327::integer, 'Ryan Hunter'::text, 'Shelly, Piper'::text, NULL::text, NULL::text, NULL::text, NULL::integer, 4::numeric, NULL::date, NULL::date, '2017-06-09'::date, '2017-06-09'::date, 'Kindle Edition'::text, 'read'::text),
  (328::integer, 'Play With Me'::text, 'Shelly, Piper'::text, NULL::text, NULL::text, 'B0DWV8388J'::text, 238::integer, 3.8::numeric, NULL::date, NULL::date, '2017-06-09'::date, '2017-06-09'::date, 'ebook'::text, 'read'::text),
  (329::integer, 'Kingdom of Ash'::text, 'Maas, Sarah J.'::text, '1619636107'::text, '9781619636101'::text, '1619636107'::text, 980::integer, 4.7::numeric, NULL::date, NULL::date, '2019-05-29'::date, '2017-06-05'::date, 'Hardcover'::text, 'read'::text),
  (330::integer, 'Tower of Dawn'::text, 'Maas, Sarah J.'::text, '1681195771'::text, '9781681195773'::text, '1681195771'::text, 660::integer, 4.2::numeric, NULL::date, NULL::date, NULL::date, '2017-06-05'::date, 'Hardcover'::text, 'unread'::text),
  (331::integer, 'The Assassin and the Empire'::text, 'Maas, Sarah J.'::text, NULL::text, NULL::text, 'B0DWV61S6R'::text, 94::integer, 4.3::numeric, '2012-07-20'::date, NULL::date, NULL::date, '2017-06-05'::date, 'ebook'::text, 'unread'::text),
  (332::integer, 'The Assassin and the Underworld'::text, 'Maas, Sarah J.'::text, NULL::text, NULL::text, 'B0FSKVB82V'::text, 102::integer, 4.3::numeric, NULL::date, NULL::date, NULL::date, '2017-06-05'::date, 'ebook'::text, 'unread'::text),
  (333::integer, 'The Assassin and the Desert'::text, 'Maas, Sarah J.'::text, NULL::text, NULL::text, 'B0DWV1K6Y6'::text, 103::integer, 4.3::numeric, NULL::date, NULL::date, NULL::date, '2017-06-05'::date, 'ebook'::text, 'unread'::text),
  (334::integer, 'The Assassin and the Pirate Lord'::text, 'Maas, Sarah J.'::text, NULL::text, NULL::text, 'B0FSKWKS8M'::text, 70::integer, 4.1::numeric, NULL::date, NULL::date, NULL::date, '2017-06-05'::date, 'ebook'::text, 'unread'::text),
  (335::integer, 'The Throne of Glass Coloring Book'::text, 'Maas, Sarah J.'::text, '1681193515'::text, '9781681193519'::text, '1681193515'::text, 96::integer, 4.6::numeric, NULL::date, NULL::date, NULL::date, '2017-05-24'::date, 'Paperback'::text, 'unread'::text),
  (336::integer, 'A Raisin in the Sun'::text, 'Hansberry, Lorraine'::text, '0375508333'::text, '9780375508332'::text, '0375508333'::text, 162::integer, 3.8::numeric, NULL::date, NULL::date, '2017-05-23'::date, '2017-05-19'::date, 'Hardcover'::text, 'read'::text),
  (337::integer, 'We Are Okay'::text, 'LaCour, Nina'::text, '0525425896'::text, '9780525425892'::text, '0525425896'::text, 236::integer, 3.9::numeric, NULL::date, NULL::date, '2017-05-03'::date, '2017-04-28'::date, 'Hardcover'::text, 'read'::text),
  (338::integer, 'The Old Man and the Sea'::text, 'Hemingway, Ernest'::text, '0684830493'::text, '9780684830490'::text, '0684830493'::text, 96::integer, 3.8::numeric, NULL::date, NULL::date, NULL::date, '2017-04-25'::date, 'Hardcover'::text, 'unread'::text),
  (339::integer, 'Geekerella'::text, 'Poston, Ashley'::text, '1594749477'::text, '9781594749476'::text, '1594749477'::text, 320::integer, 3.8::numeric, NULL::date, NULL::date, '2017-05-31'::date, '2017-04-25'::date, 'Hardcover'::text, 'read'::text),
  (340::integer, 'Rook'::text, 'Cameron, Sharon'::text, '1338032461'::text, '9781338032468'::text, '1338032461'::text, 464::integer, 3.7::numeric, NULL::date, NULL::date, NULL::date, '2017-03-28'::date, 'Paperback'::text, 'unread'::text),
  (341::integer, 'You Don''t Know My Name'::text, 'Orlando, Kristen'::text, '1250084113'::text, '9781250084118'::text, '1250084113'::text, 304::integer, 3.6::numeric, NULL::date, NULL::date, NULL::date, '2017-03-02'::date, 'Hardcover'::text, 'unread'::text),
  (342::integer, 'The Great Gatsby'::text, 'Fitzgerald, F. Scott'::text, '0743273567'::text, '9780743273565'::text, '0743273567'::text, 180::integer, 3.9::numeric, NULL::date, NULL::date, '2017-02-28'::date, '2017-02-28'::date, 'Paperback'::text, 'read'::text),
  (343::integer, 'Trust Me, I''m Trouble'::text, 'Summer, Mary Elizabeth'::text, '0385744145'::text, '9780385744140'::text, '0385744145'::text, 368::integer, 3.8::numeric, NULL::date, NULL::date, NULL::date, '2017-02-21'::date, 'Hardcover'::text, 'unread'::text),
  (344::integer, 'Trust Me, I''m Lying'::text, 'Summer, Mary Elizabeth'::text, '0385744064'::text, '9780385744065'::text, '0385744064'::text, 336::integer, 3.6::numeric, NULL::date, NULL::date, '2017-02-16'::date, '2017-02-05'::date, 'Hardcover'::text, 'read'::text),
  (345::integer, 'Wayfarer'::text, 'Bracken, Alexandra'::text, '1484715764'::text, '9781484715765'::text, '1484715764'::text, 544::integer, 3.8::numeric, NULL::date, NULL::date, NULL::date, '2017-01-25'::date, 'Hardcover'::text, 'unread'::text),
  (346::integer, 'Gemina'::text, 'Kaufman, Amie'::text, '0553499165'::text, '9780553499162'::text, '0553499165'::text, 659::integer, 4.4::numeric, NULL::date, NULL::date, '2017-03-07'::date, '2016-10-10'::date, 'Library Binding'::text, 'read'::text),
  (347::integer, 'Hoax'::text, 'Stone, C.L.'::text, NULL::text, NULL::text, 'B01K3010Y6'::text, 271::integer, 4.3::numeric, NULL::date, NULL::date, NULL::date, '2016-10-10'::date, 'Kindle Edition'::text, 'unread'::text),
  (348::integer, 'Meeting Sang: Victor'::text, 'Stone, C.L.'::text, NULL::text, NULL::text, 'B0DM15V6K9'::text, 24::integer, 4.3::numeric, '2016-07-27'::date, NULL::date, NULL::date, '2016-10-10'::date, 'ebook'::text, 'unread'::text),
  (349::integer, 'Cheating at Solitaire'::text, 'Carter, Ally'::text, '0425205746'::text, '9780425205747'::text, '0425205746'::text, 272::integer, 3.5::numeric, NULL::date, NULL::date, NULL::date, '2016-10-10'::date, 'Paperback'::text, 'unread'::text),
  (350::integer, 'Before the Fall: Arrival'::text, 'Carter, Ally'::text, '0545872634'::text, '9780545872638'::text, 'B00SI7TQK2'::text, 13::integer, 3.9::numeric, NULL::date, NULL::date, NULL::date, '2016-10-10'::date, 'Kindle Edition'::text, 'unread'::text),
  (351::integer, 'Learning to Play Gin'::text, 'Carter, Ally'::text, '0425211924'::text, '9780425211922'::text, '0425211924'::text, 288::integer, 3.6::numeric, NULL::date, NULL::date, NULL::date, '2016-10-10'::date, 'Paperback'::text, 'unread'::text),
  (352::integer, 'Untitled'::text, 'Carter, Ally'::text, NULL::text, NULL::text, 'B0DTSZ85DC'::text, NULL::integer, NULL::numeric, NULL::date, NULL::date, NULL::date, '2016-10-10'::date, 'Unknown Binding'::text, 'unread'::text),
  (353::integer, 'Before the Fall: Departure'::text, 'Carter, Ally'::text, NULL::text, NULL::text, 'B0DM16HTG2'::text, 12::integer, 3.9::numeric, NULL::date, NULL::date, NULL::date, '2016-10-10'::date, 'ebook'::text, 'unread'::text),
  (354::integer, 'Take the Key and Lock Her Up'::text, 'Carter, Ally'::text, '0545654955'::text, '9780545654951'::text, '0545654955'::text, 336::integer, 4.1::numeric, NULL::date, NULL::date, '2019-06-08'::date, '2016-10-10'::date, 'Hardcover'::text, 'read'::text),
  (355::integer, 'Classiﬁed Material'::text, 'Carter, Ally'::text, NULL::text, NULL::text, 'B0DTSLMV5M'::text, 36::integer, 3.9::numeric, NULL::date, NULL::date, NULL::date, '2016-10-10'::date, 'Webpage'::text, 'unread'::text),
  (356::integer, 'Gallagher Girls Boxed Set'::text, 'Carter, Ally'::text, '1423136799'::text, '9781423136798'::text, '1423136799'::text, 832::integer, 4.5::numeric, NULL::date, NULL::date, NULL::date, '2016-10-10'::date, 'Paperback'::text, 'unread'::text),
  (357::integer, 'See How They Run'::text, 'Carter, Ally'::text, NULL::text, '9780545654845'::text, '054565484X'::text, 323::integer, 4.1::numeric, NULL::date, NULL::date, '2019-05-31'::date, '2016-10-10'::date, 'Hardcover'::text, 'read'::text),
  (358::integer, 'Perfect Scoundrels'::text, 'Carter, Ally'::text, '1423166000'::text, '9781423166009'::text, '1423166000'::text, 328::integer, 4.2::numeric, NULL::date, NULL::date, NULL::date, '2016-10-10'::date, 'Hardcover'::text, 'unread'::text),
  (359::integer, 'Shadow Falls: The Next Chapter: Taken at Dusk and Whispers at Moonrise'::text, 'Hunter, C.C.'::text, '1250066956'::text, '9781250066954'::text, '1250066956'::text, 784::integer, 4.5::numeric, NULL::date, NULL::date, NULL::date, '2016-10-10'::date, 'Paperback'::text, 'unread'::text),
  (360::integer, 'The Beginning: Born at Midnight and Awake at Dawn'::text, 'Hunter, C.C.'::text, '1250036836'::text, NULL::text, '1250036836'::text, 816::integer, 4.4::numeric, NULL::date, NULL::date, NULL::date, '2016-10-10'::date, 'Paperback'::text, 'unread'::text),
  (361::integer, 'Shadow Falls, Complete Series'::text, 'Hunter, C.C.'::text, '1466849657'::text, '9781466849655'::text, '1466849657'::text, NULL::integer, NULL::numeric, NULL::date, NULL::date, NULL::date, '2016-10-10'::date, 'Unknown Binding'::text, 'unread'::text),
  (362::integer, 'Midnight Hour'::text, 'Hunter, C.C.'::text, '1250035880'::text, '9781250035882'::text, '1250035880'::text, 416::integer, 4.3::numeric, NULL::date, NULL::date, '2019-08-16'::date, '2016-10-10'::date, 'Paperback'::text, 'read'::text),
  (363::integer, 'Almost Midnight'::text, 'Hunter, C.C.'::text, '1250081009'::text, '9781250081001'::text, '1250081009'::text, 407::integer, 4.3::numeric, NULL::date, NULL::date, '2019-08-17'::date, '2016-10-10'::date, 'Paperback'::text, 'read'::text),
  (364::integer, 'Spellbinder'::text, 'Hunter, C.C.'::text, NULL::text, NULL::text, 'B00VE732LC'::text, 147::integer, 4.2::numeric, NULL::date, NULL::date, NULL::date, '2016-10-10'::date, 'Kindle Edition'::text, 'unread'::text),
  (365::integer, 'Unspoken'::text, 'Hunter, C.C.'::text, '125006709X'::text, '9781250067098'::text, '125006709X'::text, 401::integer, 4.3::numeric, NULL::date, NULL::date, '2019-08-12'::date, '2016-10-10'::date, 'Paperback'::text, 'read'::text),
  (366::integer, 'The Rising Dark: A Darkest Minds Collection'::text, 'Bracken, Alexandra'::text, '1786540665'::text, '9781786540669'::text, 'B078JHPWVX'::text, 162::integer, 4.1::numeric, NULL::date, NULL::date, NULL::date, '2016-10-10'::date, 'Kindle Edition'::text, 'unread'::text),
  (367::integer, 'Sparks Rise'::text, 'Bracken, Alexandra'::text, '1484724208'::text, '9781484724200'::text, 'B00MQD7KLQ'::text, 110::integer, 4.3::numeric, NULL::date, NULL::date, NULL::date, '2016-10-10'::date, 'Kindle Edition'::text, 'unread'::text),
  (368::integer, 'In Time'::text, 'Bracken, Alexandra'::text, '1423199235'::text, '9781423199236'::text, NULL::text, NULL::integer, 4.1::numeric, '2013-07-16'::date, NULL::date, NULL::date, '2016-10-10'::date, 'Kindle Edition'::text, 'unread'::text),
  (369::integer, 'Passenger'::text, 'Bracken, Alexandra'::text, '1484715772'::text, '9781484715772'::text, '1484715772'::text, 496::integer, 3.7::numeric, NULL::date, NULL::date, NULL::date, '2016-10-10'::date, 'Hardcover'::text, 'unread'::text),
  (370::integer, 'In the Afterlight'::text, 'Bracken, Alexandra'::text, '1423157524'::text, '9781423157526'::text, '1423157524'::text, 535::integer, 4.2::numeric, NULL::date, NULL::date, NULL::date, '2016-10-10'::date, 'Hardcover'::text, 'unread'::text),
  (371::integer, 'The Lunar Chronicles Coloring Book'::text, 'Meyer, Marissa'::text, '1250123607'::text, '9781250123602'::text, '1250123607'::text, 96::integer, 4.6::numeric, NULL::date, NULL::date, NULL::date, '2016-10-10'::date, 'Paperback'::text, 'unread'::text),
  (372::integer, 'Because You Love to Hate Me: 13 Tales of Villainy'::text, 'Ameriie'::text, '1681193647'::text, '9781681193649'::text, '1681193647'::text, 368::integer, 3.4::numeric, '2017-07-11'::date, NULL::date, NULL::date, '2016-10-10'::date, 'Hardcover'::text, 'unread'::text),
  (373::integer, 'Wires and Nerve'::text, 'Meyer, Marissa'::text, '1250078261'::text, '9781250078261'::text, '1250078261'::text, 238::integer, 4::numeric, NULL::date, NULL::date, NULL::date, '2016-10-10'::date, 'Hardcover'::text, 'unread'::text),
  (374::integer, 'Heartless'::text, 'Meyer, Marissa'::text, '1250044650'::text, '9781250044655'::text, '1250044650'::text, 453::integer, 4::numeric, NULL::date, NULL::date, NULL::date, '2016-10-10'::date, 'Hardcover'::text, 'unread'::text),
  (375::integer, 'The Queen''s Army'::text, 'Meyer, Marissa'::text, NULL::text, NULL::text, 'B0DLTD7LBL'::text, 23::integer, 3.9::numeric, NULL::date, NULL::date, NULL::date, '2016-10-10'::date, 'ebook'::text, 'unread'::text),
  (376::integer, 'Glitches'::text, 'Meyer, Marissa'::text, NULL::text, NULL::text, 'B0DLT8Z87K'::text, 32::integer, 3.9::numeric, NULL::date, NULL::date, NULL::date, '2016-10-10'::date, 'ebook'::text, 'unread'::text),
  (377::integer, 'Through the Dark'::text, 'Bracken, Alexandra'::text, '1484756878'::text, '9781484756874'::text, '1484756878'::text, 400::integer, 4.2::numeric, NULL::date, NULL::date, NULL::date, '2016-10-10'::date, 'Hardcover'::text, 'unread'::text),
  (378::integer, 'Open Road Summer'::text, 'Lord, Emery'::text, NULL::text, NULL::text, 'B0DLT8YZCN'::text, 342::integer, 3.8::numeric, NULL::date, NULL::date, NULL::date, '2016-10-10'::date, 'ebook'::text, 'unread'::text),
  (379::integer, 'Truthwitch'::text, 'Dennard, Susan'::text, NULL::text, NULL::text, NULL::text, NULL::integer, 3.8::numeric, NULL::date, NULL::date, NULL::date, '2016-10-10'::date, 'ebook'::text, 'unread'::text),
  (380::integer, 'The Midnight Star'::text, 'Lu, Marie'::text, '0399167854'::text, '9780399167850'::text, '0399167854'::text, 316::integer, 4::numeric, NULL::date, NULL::date, NULL::date, '2016-10-10'::date, 'Hardcover'::text, 'unread'::text),
  (381::integer, 'Stars Above'::text, 'Meyer, Marissa'::text, '1250091845'::text, '9781250091840'::text, '1250091845'::text, 369::integer, 4.1::numeric, NULL::date, NULL::date, NULL::date, '2016-10-10'::date, 'Hardcover'::text, 'unread'::text),
  (382::integer, 'A Court of Mist and Fury'::text, 'Maas, Sarah J.'::text, NULL::text, NULL::text, 'B0DT172F4H'::text, 626::integer, 4.6::numeric, NULL::date, NULL::date, NULL::date, '2016-10-10'::date, 'Kindle Edition'::text, 'unread'::text),
  (383::integer, 'Empire of Storms'::text, 'Maas, Sarah J.'::text, NULL::text, NULL::text, 'B0FSKMMXSM'::text, 689::integer, 4.6::numeric, NULL::date, NULL::date, NULL::date, '2016-10-10'::date, 'Hardcover'::text, 'unread'::text),
  (384::integer, 'Days of Blood & Starlight'::text, 'Taylor, Laini'::text, '0316133973'::text, '9780316133975'::text, '0316133973'::text, 517::integer, 4.1::numeric, NULL::date, NULL::date, NULL::date, '2016-10-10'::date, 'Hardcover'::text, 'unread'::text),
  (385::integer, 'A Conjuring of Light'::text, 'Schwab, V.E.'::text, '0765387468'::text, '9780765387462'::text, '0765387468'::text, 624::integer, 4.2::numeric, NULL::date, NULL::date, NULL::date, '2016-09-10'::date, 'Hardcover'::text, 'unread'::text),
  (386::integer, 'A Gathering of Shadows'::text, 'Schwab, V.E.'::text, '0765376474'::text, '9780765376473'::text, '0765376474'::text, 512::integer, 4.1::numeric, NULL::date, NULL::date, NULL::date, '2016-09-10'::date, 'Hardcover'::text, 'unread'::text),
  (387::integer, 'Vicious'::text, 'Schwab, V.E.'::text, '0765335344'::text, '9780765335340'::text, '0765335344'::text, 368::integer, 4.1::numeric, NULL::date, NULL::date, NULL::date, '2016-09-10'::date, 'Hardcover'::text, 'unread'::text),
  (388::integer, 'A Darker Shade of Magic'::text, 'Schwab, V.E.'::text, '0765376458'::text, '9780765376459'::text, '0765376458'::text, 400::integer, 4::numeric, NULL::date, NULL::date, NULL::date, '2016-09-10'::date, 'Hardcover'::text, 'unread'::text),
  (389::integer, 'Rebel'::text, 'Tintera, Amy'::text, '0062217100'::text, '9780062217103'::text, '0062217100'::text, 340::integer, 3.9::numeric, NULL::date, NULL::date, NULL::date, '2016-09-10'::date, 'Hardcover'::text, 'unread'::text),
  (390::integer, 'Fahrenheit 451'::text, 'Bradbury, Ray'::text, '0007491565'::text, '9780007491568'::text, '0007491565'::text, 227::integer, 3.9::numeric, '2013-03-28'::date, NULL::date, NULL::date, '2016-08-19'::date, 'Hardcover'::text, 'unread'::text),
  (391::integer, 'First Kiss'::text, 'Stone, C.L.'::text, NULL::text, NULL::text, 'B0DSZYP3R4'::text, 377::integer, 4.4::numeric, NULL::date, NULL::date, NULL::date, '2016-08-10'::date, 'Kindle Edition'::text, 'unread'::text),
  (392::integer, 'Rock and a Hard Place'::text, 'Stanton, Angie'::text, NULL::text, NULL::text, 'B004Z8SBD6'::text, 207::integer, 3.7::numeric, NULL::date, NULL::date, NULL::date, '2016-07-27'::date, 'Kindle Edition'::text, 'unread'::text),
  (393::integer, 'Unbreakable'::text, 'Hunter, C.C.'::text, NULL::text, NULL::text, 'B00N04XUNM'::text, 78::integer, 4.1::numeric, NULL::date, NULL::date, NULL::date, '2016-07-27'::date, 'Kindle Edition'::text, 'unread'::text),
  (394::integer, 'Eternal'::text, 'Hunter, C.C.'::text, '1250044618'::text, '9781250044617'::text, '1250044618'::text, 386::integer, 4.3::numeric, NULL::date, NULL::date, NULL::date, '2016-07-27'::date, 'Paperback'::text, 'unread'::text),
  (395::integer, 'Saved at Sunrise'::text, 'Hunter, C.C.'::text, '1466835567'::text, '9781466835566'::text, '1466835567'::text, 100::integer, 4.2::numeric, NULL::date, NULL::date, NULL::date, '2016-07-27'::date, 'Kindle Edition'::text, 'unread'::text),
  (396::integer, 'Turned at Dark'::text, 'Hunter, C.C.'::text, '1429996471'::text, '9781429996471'::text, '1429996471'::text, 32::integer, 4::numeric, NULL::date, NULL::date, NULL::date, '2016-07-27'::date, 'Kindle Edition'::text, 'unread'::text),
  (397::integer, 'Reborn'::text, 'Hunter, C.C.'::text, NULL::text, NULL::text, NULL::text, 400::integer, 4.3::numeric, NULL::date, NULL::date, NULL::date, '2016-07-27'::date, 'Paperback'::text, 'unread'::text),
  (398::integer, 'Chosen at Nightfall'::text, 'Hunter, C.C.'::text, '1250012899'::text, '9781250012890'::text, '1250012899'::text, 400::integer, 4.3::numeric, NULL::date, NULL::date, NULL::date, '2016-07-27'::date, 'Paperback'::text, 'unread'::text),
  (399::integer, 'Taken at Dusk'::text, 'Hunter, C.C.'::text, '0312624697'::text, '9780312624699'::text, '0312624697'::text, 380::integer, 4.2::numeric, NULL::date, NULL::date, NULL::date, '2016-07-27'::date, 'Paperback'::text, 'unread'::text),
  (400::integer, 'Awake at Dawn'::text, 'Hunter, C.C.'::text, '0312624689'::text, '9780312624682'::text, '0312624689'::text, 383::integer, 4.2::numeric, NULL::date, NULL::date, NULL::date, '2016-07-27'::date, 'Paperback'::text, 'unread'::text),
  (404::integer, 'Untitled'::text, NULL::text, NULL::text, NULL::text, NULL::text, NULL::integer, NULL::numeric, NULL::date, NULL::date, NULL::date, '2016-07-21'::date, 'Unknown Binding'::text, 'unread'::text),
  (416::integer, 'Cress'::text, NULL::text, '0312642970'::text, '9780312642976'::text, '0312642970'::text, 552::integer, 4.3::numeric, NULL::date, NULL::date, NULL::date, '2016-07-21'::date, 'Hardcover'::text, 'unread'::text),
  (421::integer, 'Scarlet'::text, NULL::text, '0312642962'::text, '9780312642969'::text, '0312642962'::text, 454::integer, 4.2::numeric, NULL::date, NULL::date, NULL::date, '2016-07-21'::date, 'Hardcover'::text, 'unread'::text),
  (427::integer, 'Fake'::text, NULL::text, NULL::text, NULL::text, 'B00R6EKLIE'::text, 374::integer, 4.1::numeric, NULL::date, NULL::date, NULL::date, '2016-01-22'::date, 'Kindle Edition'::text, 'unread'::text),
  (430::integer, 'Liar'::text, NULL::text, NULL::text, NULL::text, 'B0DTTHG573'::text, 343::integer, 4.2::numeric, NULL::date, NULL::date, NULL::date, '2016-01-22'::date, 'Kindle Edition'::text, 'unread'::text),
  (435::integer, 'Thief'::text, NULL::text, NULL::text, NULL::text, 'B0DT1D9VNL'::text, 311::integer, 4::numeric, NULL::date, NULL::date, NULL::date, '2016-01-22'::date, 'Kindle Edition'::text, 'unread'::text),
  (440::integer, 'Winter'::text, NULL::text, '0312642989'::text, '9780312642983'::text, '0312642989'::text, 827::integer, 4.4::numeric, NULL::date, NULL::date, '2015-12-26'::date, '2015-11-23'::date, 'Hardcover'::text, 'read'::text),
  (446::integer, 'Fairest'::text, NULL::text, '1476447527'::text, '9781476447520'::text, 'B0087XDOYG'::text, 247::integer, 4.1::numeric, NULL::date, NULL::date, NULL::date, '2015-11-19'::date, 'Kindle Edition'::text, 'unread'::text),
  (447::integer, 'Fairest'::text, NULL::text, '1250060559'::text, '9781250060556'::text, '1250060559'::text, 222::integer, 3.9::numeric, NULL::date, NULL::date, NULL::date, '2015-11-19'::date, 'Hardcover'::text, 'unread'::text),
  (499::integer, 'Cinder'::text, NULL::text, '0312641893'::text, '9780312641894'::text, '0312641893'::text, 390::integer, 4.1::numeric, NULL::date, NULL::date, NULL::date, '2015-09-25'::date, 'Hardcover'::text, 'unread'::text),
  (500::integer, 'The Lightning Thief'::text, NULL::text, NULL::text, NULL::text, NULL::text, NULL::integer, NULL::numeric, NULL::date, NULL::date, NULL::date, NULL::date, NULL::text, 'unread'::text),
  (501::integer, 'A Court of Thorns and Roses'::text, NULL::text, NULL::text, NULL::text, NULL::text, NULL::integer, NULL::numeric, NULL::date, NULL::date, NULL::date, NULL::date, NULL::text, 'unread'::text),
  (502::integer, 'Red Queen'::text, NULL::text, NULL::text, NULL::text, NULL::text, NULL::integer, NULL::numeric, NULL::date, NULL::date, NULL::date, NULL::date, NULL::text, 'unread'::text),
  (503::integer, 'Throne of Glass'::text, 'Maas, Sarah J.'::text, NULL::text, NULL::text, NULL::text, NULL::integer, NULL::numeric, NULL::date, NULL::date, NULL::date, NULL::date, NULL::text, 'unread'::text),
  (504::integer, 'Harry Potter and the Sorcerer''s Stone'::text, NULL::text, NULL::text, NULL::text, NULL::text, NULL::integer, NULL::numeric, NULL::date, NULL::date, NULL::date, NULL::date, NULL::text, 'unread'::text),
  (505::integer, 'Saint Anything'::text, NULL::text, NULL::text, NULL::text, NULL::text, NULL::integer, NULL::numeric, NULL::date, NULL::date, NULL::date, NULL::date, NULL::text, 'unread'::text),
  (506::integer, 'Double Crossed: A Spies and Thieves Story'::text, NULL::text, NULL::text, NULL::text, NULL::text, NULL::integer, NULL::numeric, NULL::date, NULL::date, NULL::date, NULL::date, NULL::text, 'unread'::text),
  (507::integer, 'Also Known As'::text, NULL::text, NULL::text, NULL::text, NULL::text, NULL::integer, NULL::numeric, NULL::date, NULL::date, NULL::date, NULL::date, NULL::text, 'unread'::text),
  (508::integer, 'I''d Tell You I Love You, But Then I''d Have to Kill You'::text, NULL::text, NULL::text, NULL::text, NULL::text, NULL::integer, NULL::numeric, NULL::date, NULL::date, NULL::date, NULL::date, NULL::text, 'unread'::text),
  (509::integer, 'The Moon and More'::text, NULL::text, NULL::text, NULL::text, NULL::text, NULL::integer, NULL::numeric, NULL::date, NULL::date, NULL::date, NULL::date, NULL::text, 'unread'::text),
  (510::integer, 'Runaway'::text, NULL::text, NULL::text, NULL::text, NULL::text, NULL::integer, NULL::numeric, NULL::date, NULL::date, NULL::date, NULL::date, NULL::text, 'unread'::text),
  (511::integer, 'Goddess Boot Camp'::text, NULL::text, NULL::text, NULL::text, NULL::text, NULL::integer, NULL::numeric, NULL::date, NULL::date, NULL::date, NULL::date, NULL::text, 'unread'::text),
  (512::integer, 'The Statistical Probability of Love at First Sight'::text, NULL::text, NULL::text, NULL::text, NULL::text, NULL::integer, NULL::numeric, NULL::date, NULL::date, NULL::date, NULL::date, NULL::text, 'unread'::text),
  (513::integer, 'Heist Society'::text, NULL::text, NULL::text, NULL::text, NULL::text, NULL::integer, NULL::numeric, NULL::date, NULL::date, NULL::date, NULL::date, NULL::text, 'unread'::text),
  (514::integer, 'Burn for Burn'::text, NULL::text, NULL::text, NULL::text, NULL::text, NULL::integer, NULL::numeric, NULL::date, NULL::date, NULL::date, NULL::date, NULL::text, 'unread'::text),
  (515::integer, 'My Heart and Other Black Holes'::text, NULL::text, NULL::text, NULL::text, NULL::text, NULL::integer, NULL::numeric, NULL::date, NULL::date, NULL::date, NULL::date, NULL::text, 'unread'::text),
  (516::integer, 'The Fill-In Boyfriend'::text, NULL::text, NULL::text, NULL::text, NULL::text, NULL::integer, NULL::numeric, NULL::date, NULL::date, NULL::date, NULL::date, NULL::text, 'unread'::text),
  (517::integer, 'What Happened to Goodbye'::text, NULL::text, NULL::text, NULL::text, NULL::text, NULL::integer, NULL::numeric, NULL::date, NULL::date, NULL::date, NULL::date, NULL::text, 'unread'::text),
  (518::integer, 'I Was Here'::text, NULL::text, NULL::text, NULL::text, NULL::text, NULL::integer, NULL::numeric, NULL::date, NULL::date, NULL::date, NULL::date, NULL::text, 'unread'::text),
  (519::integer, 'The Geography of You and Me'::text, NULL::text, NULL::text, NULL::text, NULL::text, NULL::integer, NULL::numeric, NULL::date, NULL::date, NULL::date, NULL::date, NULL::text, 'unread'::text),
  (520::integer, 'Ten Things We Did'::text, NULL::text, NULL::text, NULL::text, NULL::text, NULL::integer, NULL::numeric, NULL::date, NULL::date, NULL::date, NULL::date, NULL::text, 'unread'::text),
  (521::integer, 'Stealing Parker'::text, NULL::text, NULL::text, NULL::text, NULL::text, NULL::integer, NULL::numeric, NULL::date, NULL::date, NULL::date, NULL::date, NULL::text, 'unread'::text),
  (522::integer, 'The Summer I Turned Pretty'::text, NULL::text, NULL::text, NULL::text, NULL::text, NULL::integer, NULL::numeric, NULL::date, NULL::date, NULL::date, NULL::date, NULL::text, 'unread'::text),
  (523::integer, 'Can You Keep a Secret?'::text, NULL::text, NULL::text, NULL::text, NULL::text, NULL::integer, NULL::numeric, NULL::date, NULL::date, NULL::date, NULL::date, NULL::text, 'unread'::text),
  (524::integer, 'Ugly Love'::text, 'Hoover, Colleen'::text, NULL::text, NULL::text, NULL::text, NULL::integer, NULL::numeric, NULL::date, NULL::date, NULL::date, NULL::date, NULL::text, 'unread'::text),
  (525::integer, 'Maybe Someday'::text, 'Hoover, Colleen'::text, NULL::text, NULL::text, NULL::text, NULL::integer, NULL::numeric, NULL::date, NULL::date, NULL::date, NULL::date, NULL::text, 'unread'::text),
  (526::integer, 'This Is What Happy Looks Like'::text, NULL::text, NULL::text, NULL::text, NULL::text, NULL::integer, NULL::numeric, NULL::date, NULL::date, NULL::date, NULL::date, NULL::text, 'unread'::text),
  (527::integer, 'Just Listen'::text, NULL::text, NULL::text, NULL::text, NULL::text, NULL::integer, NULL::numeric, NULL::date, NULL::date, NULL::date, NULL::date, NULL::text, 'unread'::text),
  (528::integer, 'Confess'::text, NULL::text, NULL::text, NULL::text, NULL::text, NULL::integer, NULL::numeric, NULL::date, NULL::date, NULL::date, NULL::date, NULL::text, 'unread'::text),
  (529::integer, 'The Distance Between Us'::text, NULL::text, NULL::text, NULL::text, NULL::text, NULL::integer, NULL::numeric, NULL::date, NULL::date, NULL::date, NULL::date, NULL::text, 'unread'::text),
  (530::integer, 'Finding Audrey'::text, NULL::text, NULL::text, NULL::text, NULL::text, NULL::integer, NULL::numeric, NULL::date, NULL::date, NULL::date, NULL::date, NULL::text, 'unread'::text),
  (531::integer, 'On the Fence'::text, NULL::text, NULL::text, NULL::text, NULL::text, NULL::integer, NULL::numeric, NULL::date, NULL::date, NULL::date, NULL::date, NULL::text, 'unread'::text),
  (532::integer, 'What I Thought Was True'::text, NULL::text, NULL::text, NULL::text, NULL::text, NULL::integer, NULL::numeric, NULL::date, NULL::date, NULL::date, NULL::date, NULL::text, 'unread'::text),
  (533::integer, 'Slammed'::text, 'Hoover, Colleen'::text, NULL::text, NULL::text, NULL::text, NULL::integer, NULL::numeric, NULL::date, NULL::date, NULL::date, NULL::date, NULL::text, 'unread'::text),
  (534::integer, 'Since You''ve Been Gone'::text, NULL::text, NULL::text, NULL::text, NULL::text, NULL::integer, NULL::numeric, NULL::date, NULL::date, NULL::date, NULL::date, NULL::text, 'unread'::text),
  (535::integer, 'Hopeless'::text, NULL::text, NULL::text, NULL::text, NULL::text, NULL::integer, NULL::numeric, NULL::date, NULL::date, NULL::date, NULL::date, NULL::text, 'unread'::text),
  (536::integer, 'I''ll Give You the Sun'::text, NULL::text, NULL::text, NULL::text, NULL::text, NULL::integer, NULL::numeric, NULL::date, NULL::date, NULL::date, NULL::date, NULL::text, 'unread'::text),
  (537::integer, 'Just One Day'::text, NULL::text, NULL::text, NULL::text, NULL::text, NULL::integer, NULL::numeric, NULL::date, NULL::date, NULL::date, NULL::date, NULL::text, 'unread'::text),
  (538::integer, 'Landline'::text, NULL::text, NULL::text, NULL::text, NULL::text, NULL::integer, NULL::numeric, NULL::date, NULL::date, NULL::date, NULL::date, NULL::text, 'unread'::text),
  (539::integer, 'Attachments'::text, 'Rowell, Rainbow'::text, NULL::text, NULL::text, NULL::text, 323::integer, NULL::numeric, NULL::date, NULL::date, NULL::date, NULL::date, NULL::text, 'unread'::text),
  (540::integer, 'All the Bright Places'::text, NULL::text, NULL::text, NULL::text, NULL::text, NULL::integer, NULL::numeric, NULL::date, NULL::date, NULL::date, NULL::date, NULL::text, 'unread'::text),
  (541::integer, 'To All the Boys I''ve Loved Before'::text, NULL::text, NULL::text, NULL::text, NULL::text, NULL::integer, NULL::numeric, NULL::date, NULL::date, NULL::date, NULL::date, NULL::text, 'unread'::text),
  (542::integer, 'Anna and the French Kiss'::text, NULL::text, NULL::text, NULL::text, NULL::text, NULL::integer, NULL::numeric, NULL::date, NULL::date, NULL::date, NULL::date, NULL::text, 'unread'::text),
  (543::integer, 'Paper Towns'::text, NULL::text, NULL::text, NULL::text, NULL::text, NULL::integer, NULL::numeric, NULL::date, NULL::date, NULL::date, NULL::date, NULL::text, 'unread'::text),
  (544::integer, 'Eleanor & Park'::text, NULL::text, NULL::text, NULL::text, NULL::text, NULL::integer, NULL::numeric, NULL::date, NULL::date, NULL::date, NULL::date, NULL::text, 'unread'::text),
  (545::integer, 'Fangirl'::text, 'Rowell, Rainbow'::text, NULL::text, NULL::text, NULL::text, NULL::integer, NULL::numeric, NULL::date, NULL::date, NULL::date, NULL::date, NULL::text, 'unread'::text),
  (546::integer, 'We Were Liars'::text, NULL::text, NULL::text, NULL::text, NULL::text, NULL::integer, NULL::numeric, NULL::date, NULL::date, NULL::date, NULL::date, NULL::text, 'unread'::text),
  (547::integer, 'My Life Next Door'::text, NULL::text, NULL::text, NULL::text, NULL::text, NULL::integer, NULL::numeric, NULL::date, NULL::date, NULL::date, NULL::date, NULL::text, 'unread'::text);

create temporary table kass_expected_seed (
  book_title text not null,
  book_author text
) on commit drop;

insert into kass_expected_seed (book_title, book_author) values
  ('Shatter Me'::text, 'Tahereh Mafi'::text),
  ('Unravel Me'::text, 'Tahereh Mafi'::text),
  ('Ignite Me'::text, 'Tahereh Mafi'::text),
  ('Restore Me'::text, 'Tahereh Mafi'::text),
  ('Defy Me'::text, 'Tahereh Mafi'::text),
  ('Imagine Me'::text, 'Tahereh Mafi'::text),
  ('Unite Me'::text, 'Tahereh Mafi'::text),
  ('Believe Me'::text, 'Tahereh Mafi'::text),
  ('Shut Up and Write the Book'::text, 'Jenna Moreci'::text),
  ('P.S. I Still Love You'::text, 'Jenny Han'::text),
  ('Always and Forever, Lara Jean'::text, 'Jenny Han'::text),
  ('Not If I Save You First'::text, 'Ally Carter'::text),
  ('All Fall Down'::text, 'Ally Carter'::text),
  ('See How They Run'::text, 'Ally Carter'::text),
  ('Take the Key and Lock Her Up'::text, 'Ally Carter'::text),
  ('The Blonde Who Came in from the Cold'::text, 'Ally Carter'::text),
  ('Blonde Identity'::text, 'Ally Carter'::text),
  ('Caraval'::text, 'Stephanie Garber'::text),
  ('Legendary'::text, 'Stephanie Garber'::text),
  ('Finale'::text, 'Stephanie Garber'::text),
  ('House of Earth and Blood'::text, 'Sarah J. Maas'::text),
  ('House of Sky and Breath'::text, 'Sarah J. Maas'::text),
  ('House of Flame and Shadow'::text, 'Sarah J. Maas'::text),
  ('Throne of Glass'::text, 'Sarah J. Maas'::text),
  ('Crown of Midnight'::text, 'Sarah J. Maas'::text),
  ('Heir of Fire'::text, 'Sarah J. Maas'::text),
  ('Queen of Shadows'::text, 'Sarah J. Maas'::text),
  ('Empire of Storms'::text, 'Sarah J. Maas'::text),
  ('Tower of Dawn'::text, 'Sarah J. Maas'::text),
  ('Kingdom of Ash'::text, 'Sarah J. Maas'::text),
  ('Peculiar Stars'::text, 'Rebecca Yarros'::text),
  ('Captivating'::text, NULL::text),
  ('A Darker Shade of Magic'::text, 'V. E. Schwab'::text),
  ('The Invisible Life of Addie LaRue'::text, 'V. E. Schwab'::text),
  ('Isles of the Emberdark'::text, 'Brandon Sanderson'::text),
  ('Heavenbreaker'::text, 'Sara Wolf'::text),
  ('The Ex Hex'::text, 'Erin Sterling'::text),
  ('The Bridge Kingdom'::text, 'Danielle L. Jensen'::text),
  ('The Traitor Queen'::text, 'Danielle L. Jensen'::text),
  ('The Inadequate Heir'::text, 'Danielle L. Jensen'::text),
  ('The Endless War'::text, 'Danielle L. Jensen'::text),
  ('The Twisted Throne'::text, 'Danielle L. Jensen'::text),
  ('Twilight'::text, 'Stephenie Meyer'::text),
  ('New Moon'::text, 'Stephenie Meyer'::text),
  ('Eclipse'::text, 'Stephenie Meyer'::text),
  ('Breaking Dawn'::text, 'Stephenie Meyer'::text),
  ('Midnight Sun'::text, 'Stephenie Meyer'::text),
  ('An Ember in the Ashes'::text, 'Sabaa Tahir'::text);

do $$
declare
  matching_users integer;
  target_user_id uuid;
  seed_count integer;
  overlap_count integer;
begin
  if btrim('KASS_ACCOUNT_EMAIL') = '' then
    raise exception 'Replace KASS_ACCOUNT_EMAIL with KK''s exact Supabase Auth email';
  end if;

  select count(*) into matching_users
  from auth.users
  where lower(email) = lower('KASS_ACCOUNT_EMAIL');

  if matching_users <> 1 then
    raise exception 'KASS_ACCOUNT_EMAIL must match exactly one Auth user';
  end if;

  select id into target_user_id
  from auth.users
  where lower(email) = lower('KASS_ACCOUNT_EMAIL');

  if not exists (select 1 from public.profiles where id = target_user_id and library_key = 'kass') then
    raise exception 'The matched Auth user must have a profile assigned to the kass library';
  end if;

  insert into kass_import_target (user_id) values (target_user_id);

  select count(*) into seed_count from kass_expected_seed;
  if seed_count <> 48 then
    raise exception 'Expected exactly 48 protected Kass seed pairs, found %', seed_count;
  end if;

  if exists (
    select 1
    from kass_expected_seed expected
    left join public.kass_library existing
      on existing.user_id = target_user_id
     and lower(btrim(existing.book_title)) = lower(btrim(expected.book_title))
     and regexp_replace(regexp_replace(lower(btrim(coalesce(existing.book_author, ''))), '^([^,]+),[[:space:]]*(.+)$', '\2 \1'), '[[:space:].]+', ' ', 'g') = regexp_replace(regexp_replace(lower(btrim(coalesce(expected.book_author, ''))), '^([^,]+),[[:space:]]*(.+)$', '\2 \1'), '[[:space:].]+', ' ', 'g')
    group by expected.book_title, expected.book_author
    having count(existing.book_id) <> 1
  ) then
    raise exception 'All 48 original Kass seed books must exist exactly once before import';
  end if;

  select count(*) into overlap_count
  from kass_goodreads_staging incoming
  join kass_expected_seed expected
    on lower(btrim(incoming.book_title)) = lower(btrim(expected.book_title))
   and regexp_replace(regexp_replace(lower(btrim(coalesce(incoming.book_author, ''))), '^([^,]+),[[:space:]]*(.+)$', '\2 \1'), '[[:space:].]+', ' ', 'g') = regexp_replace(regexp_replace(lower(btrim(coalesce(expected.book_author, ''))), '^([^,]+),[[:space:]]*(.+)$', '\2 \1'), '[[:space:].]+', ' ', 'g');

  if overlap_count <> 17 then
    raise exception 'Expected 17 exact CSV overlaps with the Kass seed inventory, found %', overlap_count;
  end if;

  if exists (
    select 1
    from kass_goodreads_staging incoming
    join kass_expected_seed expected
      on lower(btrim(incoming.book_title)) = lower(btrim(expected.book_title))
    where incoming.book_author is null
      and nullif(btrim(expected.book_author), '') is not null
  ) then
    raise exception 'A Goodreads row has a protected Kass title but an untrusted author; resolve it before importing';
  end if;

  if exists (
    select 1
    from kass_goodreads_staging incoming
    join public.kass_library existing
      on existing.user_id = target_user_id
     and existing.goodreads_row = incoming.goodreads_row
    where lower(btrim(existing.book_title)) <> lower(btrim(incoming.book_title))
  ) then
    raise exception 'A Goodreads source row number already belongs to a different Kass title';
  end if;
end;
$$;

create temporary table kass_import_merge_map (
  goodreads_row integer primary key,
  book_id bigint not null unique
) on commit drop;

with source_rows as (
  select incoming.*,
         lower(btrim(incoming.book_title)) as title_key,
         regexp_replace(regexp_replace(lower(btrim(coalesce(incoming.book_author, ''))), '^([^,]+),[[:space:]]*(.+)$', '\2 \1'), '[[:space:].]+', ' ', 'g') as author_key,
         count(*) over (
           partition by lower(btrim(incoming.book_title)),
                        regexp_replace(regexp_replace(lower(btrim(coalesce(incoming.book_author, ''))), '^([^,]+),[[:space:]]*(.+)$', '\2 \1'), '[[:space:].]+', ' ', 'g')
         ) as source_pair_count
  from kass_goodreads_staging incoming
), candidates as (
  select incoming.goodreads_row,
         incoming.source_pair_count,
         incoming.title_key,
         incoming.author_key,
         existing.book_id,
         (
           (incoming.isbn is not null and incoming.isbn in (existing.isbn, existing.isbn13))
           or (incoming.isbn13 is not null and incoming.isbn13 in (existing.isbn, existing.isbn13))
         ) as identifiers_match,
         (incoming.isbn is not null or incoming.isbn13 is not null) as source_has_isbn,
         (existing.isbn is not null or existing.isbn13 is not null) as existing_has_isbn
  from source_rows incoming
  join kass_import_target target on true
  join public.kass_library existing
    on existing.user_id = target.user_id
   and lower(btrim(existing.book_title)) = incoming.title_key
   and regexp_replace(regexp_replace(lower(btrim(coalesce(existing.book_author, ''))), '^([^,]+),[[:space:]]*(.+)$', '\2 \1'), '[[:space:].]+', ' ', 'g') = incoming.author_key
   and (existing.goodreads_row is null or existing.goodreads_row = incoming.goodreads_row)
), ranked as (
  select candidates.*,
         count(*) over (partition by goodreads_row) as pair_match_count,
         count(*) filter (where identifiers_match) over (partition by goodreads_row) as id_match_count,
         count(*) filter (where identifiers_match) over (partition by title_key, author_key) as pair_id_match_count
  from candidates
)
insert into kass_import_merge_map (goodreads_row, book_id)
select goodreads_row, book_id
from ranked
where (identifiers_match and id_match_count = 1 and pair_id_match_count = 1)
   or (source_pair_count = 1 and pair_match_count = 1
       and not (source_has_isbn and existing_has_isbn and not identifiers_match));

do $$
declare
  merged_rows integer;
  inserted_rows integer;
begin
  update public.kass_library existing
  set goodreads_row = coalesce(existing.goodreads_row, incoming.goodreads_row),
      isbn = coalesce(nullif(btrim(existing.isbn), ''), incoming.isbn),
      isbn13 = coalesce(nullif(btrim(existing.isbn13), ''), incoming.isbn13),
      asin = coalesce(nullif(btrim(existing.asin), ''), incoming.asin),
      pages = coalesce(existing.pages, incoming.pages),
      avg_rating = coalesce(existing.avg_rating, incoming.avg_rating),
      date_pub = coalesce(existing.date_pub, incoming.date_pub),
      format = coalesce(nullif(btrim(existing.format), ''), incoming.format)
  from kass_import_merge_map matched
  join kass_goodreads_staging incoming using (goodreads_row)
  join kass_import_target target on true
  where existing.book_id = matched.book_id
    and existing.user_id = target.user_id
    and (existing.goodreads_row is null or existing.goodreads_row = incoming.goodreads_row);
  get diagnostics merged_rows = row_count;

  insert into public.kass_library (
    user_id, goodreads_row, book_title, book_author, isbn, isbn13, asin, pages,
    avg_rating, date_pub, date_started, book_read_at, goodreads_date_added,
    format, status
  )
  select target.user_id, incoming.goodreads_row, incoming.book_title, incoming.book_author,
         incoming.isbn, incoming.isbn13, incoming.asin, incoming.pages,
         incoming.avg_rating, incoming.date_pub, incoming.date_started,
         incoming.book_read_at, incoming.goodreads_date_added, incoming.format, incoming.status
  from kass_goodreads_staging incoming
  join kass_import_target target on true
  where not exists (
    select 1 from kass_import_merge_map matched
    where matched.goodreads_row = incoming.goodreads_row
  )
  on conflict (user_id, goodreads_row) where goodreads_row is not null do nothing;
  get diagnostics inserted_rows = row_count;

  raise notice 'Kass Goodreads import complete: % existing rows received missing bibliographic fields; % new rows inserted; existing personal fields were preserved',
    merged_rows, inserted_rows;
end;
$$;

commit;
