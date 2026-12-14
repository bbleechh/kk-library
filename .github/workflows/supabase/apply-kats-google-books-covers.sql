-- Run this entire script as one query in the Supabase SQL Editor.
-- Apply reliable Google Books cover selections to Kat's Goodreads-imported books.
-- Covers only rows with Goodreads identifiers explicitly searched; this updates
-- only public.kats_library.cover_url. 93 selections have high confidence and
-- 7 are medium confidence; the other 103 records were omitted because results
-- were low-confidence, unavailable, or rate-limited. Review editions in the app.
-- This atomic block verifies every selected row before committing any changes.
do $$
declare
  expected_count integer;
  missing_count integer;
  updated_count integer;
begin
  create temporary table kats_google_books_cover_updates (
    goodreads_row integer primary key,
    book_title text not null,
    book_author text not null,
    candidate_title text not null,
    candidate_author text not null,
    candidate_isbn text not null,
    selection_confidence text not null check (selection_confidence in ('high','medium')),
    isbn_exact_match text not null check (isbn_exact_match in ('yes','no')),
    cover_url text not null
  ) on commit drop;

  insert into kats_google_books_cover_updates (
    goodreads_row, book_title, book_author, candidate_title, candidate_author,
    candidate_isbn, selection_confidence, isbn_exact_match, cover_url
  ) values
    (2, 'The Outlaw Witch of Sherwood', 'Hansen, Brittany', 'The Outlaw Witch of Sherwood', 'Brittany Hansen', '9798991546904', 'high', 'yes', 'https://books.google.com/books/content?id=sssb0QEACAAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (3, 'The Washwoman at the River''s End (The Curse of the Fates, #1)', 'Shade, Megan', 'The Washwoman at the River''s End', 'Megan Shade', '9798987832448', 'high', 'yes', 'https://books.google.com/books/content?id=cDcy0gEACAAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (4, 'Under the Iron Sky (The Iron Sky Trilogy, #1)', 'Emerald, A.T.', 'Under the Iron Sky', 'A. T. Emerald', '9798217376933', 'high', 'yes', 'https://books.google.com/books/content?id=O_zQEQAAQBAJ&printsec=frontcover&img=1&zoom=1&edge=curl&source=gbs_api'),
    (8, 'Rites of the Starling (Shield of Sparrows, #2)', 'Perry, Devney', 'Rites of the Starling', 'Devney Perry', '9781682816752; 1682816753', 'high', 'yes', 'https://books.google.com/books/content?id=vTqDEQAAQBAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (9, 'Threshing Day (The Empyrean, #3.5)', 'Yarros, Rebecca', 'Threshing Day', 'Rebecca Yarros', '9781682818527; 1682818527', 'high', 'yes', 'https://books.google.com/books/content?id=vW7cEQAAQBAJ&printsec=frontcover&img=1&zoom=1&edge=curl&source=gbs_api'),
    (10, 'Fury Bound (The Wolves of Ruin, #2)', 'Sorensen, Sable', 'Fury Bound', 'Sable Sorensen', '9780316601436; 0316601438', 'high', 'yes', 'https://books.google.com/books/content?id=oENeEQAAQBAJ&printsec=frontcover&img=1&zoom=1&edge=curl&source=gbs_api'),
    (11, 'The Wrath Gods Reap (The Crucible, #3)', 'Owen, Abigail', 'The Wrath Gods Reap', 'Abigail Owen', '9781682816745; 1682816745', 'high', 'yes', 'https://books.google.com/books/content?id=wzqDEQAAQBAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (12, 'A Court of Splintered Harmony (A Court of Thorns and Roses, #6)', 'Maas, Sarah J.', 'A Court of Splintered Harmony', 'Sarah J. Maas', '9781639739134; 1639739130', 'high', 'yes', 'https://books.google.com/books/content?id=6mLGEQAAQBAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (13, 'Storm of Secrets and Sorrow (The Legacy, #2)', 'Roehrich, Melissa K.', 'Storm of Secrets and Sorrow: Deluxe Special Edition', 'Melissa K. Roehrich', '9781496760302; 1496760301', 'high', 'yes', 'https://books.google.com/books/content?id=vze7EQAAQBAJ&printsec=frontcover&img=1&zoom=1&edge=curl&source=gbs_api'),
    (14, 'The Throne of Broken Gods (Gods & Monsters, #2)', 'Nicole, Amber V.', 'The Throne of Broken Gods: Deluxe Limited Edition', 'Amber V. Nicole', '9781496758071; 1496758072', 'high', 'yes', 'https://books.google.com/books/content?id=S0eaEQAAQBAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (15, 'Rain of Shadows and Endings (The Legacy, #1)', 'Roehrich, Melissa K.', 'Rain of Shadows and Endings: Deluxe Special Edition', 'Melissa K. Roehrich', '9781496760296; 1496760298', 'high', 'yes', 'https://books.google.com/books/content?id=zgqXEQAAQBAJ&printsec=frontcover&img=1&zoom=1&edge=curl&source=gbs_api'),
    (16, 'The Book of Azrael (Gods & Monsters, #1)', 'Nicole, Amber V.', 'The Book of Azrael: Deluxe Limited Edition', 'Amber V. Nicole', '9781496758040; 1496758048', 'high', 'yes', 'https://books.google.com/books/content?id=c8pmEQAAQBAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (17, 'The Stolen Crown (The Ever Seas, #4)', 'Andrews, L.J.', 'The Stolen Crown', 'LJ Andrews', '9780593955116; 0593955110', 'high', 'yes', 'https://books.google.com/books/content?id=uzTBEQAAQBAJ&printsec=frontcover&img=1&zoom=1&edge=curl&source=gbs_api'),
    (18, 'Stormside (Starside, #2)', 'Aster, Alex', 'Stormside', 'Alex Aster', '9781037202827; 1037202821', 'high', 'yes', 'https://books.google.com/books/content?id=hXXUEQAAQBAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (19, 'Starside (Starside, #1)', 'Aster, Alex', 'Starside (Standard Edition)', 'Alex Aster', '0063479796; 9780063479791', 'high', 'yes', 'https://books.google.com/books/content?id=4NNx0QEACAAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (20, 'Untitled (Fae & Alchemy, #3)', 'Hart, Callie', 'Fae & Alchemy 3', 'Callie Hart', '9781399745543; 1399745549', 'high', 'yes', 'https://books.google.com/books/content?id=UkOWEQAAQBAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (22, 'Threshing Day (The Empyrean, #3.5)', 'Yarros, Rebecca', 'Threshing Day (Wing and Claw Collection)', 'Rebecca Yarros', '9781682818084; 168281808X', 'high', 'yes', 'https://books.google.com/books/content?id=ST_REQAAQBAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (23, 'Cursed City (Harker Academy, #2)', 'Golden, Kate', 'Cursed City', 'Kate Golden', '9781529443752; 152944375X', 'high', 'yes', 'https://books.google.com/books/content?id=Ac2QEQAAQBAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (24, 'Half City (Harker Academy, #1)', 'Golden, Kate', 'Half City', 'Kate Golden', '9780593953433; 0593953436', 'high', 'yes', 'https://books.google.com/books/content?id=nQdqEQAAQBAJ&printsec=frontcover&img=1&zoom=1&edge=curl&source=gbs_api'),
    (25, 'Mother of Death & Dawn (The War of Lost Hearts, #3)', 'Broadbent, Carissa', 'Mother of Death and Dawn (War of Lost Hearts 3)', 'Carissa Broadbent', '9783646940381; 3646940387', 'high', 'no', 'https://books.google.com/books/content?id=Bm6TEQAAQBAJ&printsec=frontcover&img=1&zoom=1&edge=curl&source=gbs_api'),
    (26, 'Children of Fallen Gods (The War of Lost Hearts, #2)', 'Broadbent, Carissa', 'Children of Fallen Gods (War of Lost Hearts 2)', 'Carissa Broadbent', '9783646940374; 3646940379', 'high', 'no', 'https://books.google.com/books/content?id=BG6TEQAAQBAJ&printsec=frontcover&img=1&zoom=1&edge=curl&source=gbs_api'),
    (27, 'Anathema (The Eating Woods, #1)', 'Lake, Keri', 'Anathema (The Eating Woods, #1)', 'Keri Lake', '9798218492182', 'high', 'no', 'https://books.google.com/books/content?id=uY3l0AEACAAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (28, 'Broken Dove (Silver Elite, #2)', 'Francis, Dani', 'Broken Dove', 'Dani Francis', '9780593875490; 0593875494', 'high', 'yes', 'https://books.google.com/books/content?id=ODR4EQAAQBAJ&printsec=frontcover&img=1&zoom=1&edge=curl&source=gbs_api'),
    (29, 'Blood & Roses Volume 1', 'Hart, Callie', 'Blood and Roses Volume 1', 'Callie Hart', '1538778491; 9781538778494', 'high', 'yes', 'https://books.google.com/books/content?id=uvJe0QEACAAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (30, 'Toe to Toe', 'Ballard, Falon', 'Toe to Toe', 'Falon Ballard', '9798217045167', 'high', 'yes', 'https://books.google.com/books/content?id=8P1kEQAAQBAJ&printsec=frontcover&img=1&zoom=1&edge=curl&source=gbs_api'),
    (34, 'Heir of Twisted Lies (Stonegate, #2)', 'Andrews, L.J.', 'Heir of Twisted Lies', 'LJ Andrews', '9780593818701; 0593818709', 'high', 'yes', 'https://books.google.com/books/content?id=mxhxEQAAQBAJ&printsec=frontcover&img=1&zoom=1&edge=curl&source=gbs_api'),
    (35, 'To Bleed a Crystal Bloom', 'Parker, Sarah A.', 'To Bleed a Crystal Bloom', 'Sarah A. Parker', '0063476533; 9780063476530', 'high', 'yes', 'https://books.google.com/books/content?id=O9dH0QEACAAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (36, 'Daggermouth (The Heart, #1)', 'Wolfe, H.M.', 'Daggermouth', 'H. M. Wolfe', '9798347122387', 'high', 'yes', 'https://books.google.com/books/content?id=xaLBEQAAQBAJ&printsec=frontcover&img=1&zoom=1&edge=curl&source=gbs_api'),
    (37, 'Alchemised', 'SenLinYu', 'Alchemised', 'SenLinYu', '9780593972700; 0593972708', 'high', 'yes', 'https://books.google.com/books/content?id=y0Y_EQAAQBAJ&printsec=frontcover&img=1&zoom=1&edge=curl&source=gbs_api'),
    (38, 'The Wrath of the Fallen (Gods & Monsters, #4)', 'Nicole, Amber V.', 'The Wrath of the Fallen', 'Amber V. Nicole', '9781496758125; 1496758129', 'high', 'yes', 'https://books.google.com/books/content?id=NgtMEQAAQBAJ&printsec=frontcover&img=1&zoom=1&edge=curl&source=gbs_api'),
    (39, 'The Lion & the Deathless Dark (Crowns of Nyaxia, #5)', 'Broadbent, Carissa', 'The Lion and the Deathless Dark (Crowns of Nyaxia 5)', 'Carissa Broadbent', '9783646941043; 3646941049', 'high', 'no', 'https://books.google.com/books/content?id=nirPEQAAQBAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (40, 'The Blonde Who Came in From the Cold (Blonde Identity, #2)', 'Carter, Ally', 'The Blonde Who Came in from the Cold', 'Ally Carter', '0063386976; 9780063386976', 'high', 'yes', 'https://books.google.com/books/content?id=xOP90AEACAAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (41, 'The Blonde Identity (Blonde Identity, #1)', 'Carter, Ally', 'The Blonde Identity', 'Ally Carter', '006327664X; 9780063276642', 'high', 'yes', 'https://books.google.com/books/content?id=v_iEzwEACAAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (42, 'Thorn Season (Thorn Season, #1)', 'Azar, Kiera', 'Thorn Season Deluxe Limited Edition', 'Kiera Azar', '0063464772; 9780063464773', 'high', 'yes', 'https://books.google.com/books/content?id=rMMZ0QEACAAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (43, 'Goldfinch (The Plated Prisoner, #6)', 'Kennedy, Raven', 'Goldfinch (Plated Prisoner #6)', 'Raven Kennedy', '9798897120291', 'high', 'no', 'https://books.google.com/books/content?id=Kkwb0QEACAAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (50, 'Elemental Awakening (Echoes of Lumoria, #1)', 'Wirkmaa, Bobbie', 'Elemental Awakening', 'Bobbie Wirkmaa', '9798999685803', 'high', 'yes', 'https://books.google.com/books/content?id=uFaL0QEACAAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (54, 'Burn of the Everflame (Kindred''s Curse, #4)', 'Cole, Penn', 'Burn of the Everflame', 'Penn Cole', '1668200228; 9781668200223', 'high', 'yes', 'https://books.google.com/books/content?id=IIL90QEACAAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (55, 'Glow of the Everflame (Kindred''s Curse, #2)', 'Cole, Penn', 'The Kindred''s Curse (Tome 2) - Glow of the Everflame', 'Penn Cole', '9782080457172; 2080457179', 'medium', 'no', 'https://books.google.com/books/content?id=rFdpEQAAQBAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (56, 'Heat of the Everflame (Kindred''s Curse, #3)', 'Cole, Penn', 'The Kindred''s Curse (Tome 3) - Heat of the Everflame', 'Penn Cole', '9782080457233; 2080457233', 'medium', 'no', 'https://books.google.com/books/content?id=WjZlEQAAQBAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (57, 'Spark of the Everflame (Kindred''s Curse, #1)', 'Cole, Penn', 'The Kindred''s Curse (Tome 1) - Spark of the Everflame', 'Penn Cole', '9782080439970; 2080439979', 'medium', 'no', 'https://books.google.com/books/content?id=PTkgEQAAQBAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (59, 'Wild Eyes (Rose Hill, #2)', 'Silver, Elsie', 'Wild Eyes', 'Elsie Silver', '1464220824; 9781464220821', 'high', 'yes', 'https://books.google.com/books/content?id=q7qr0AEACAAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (60, 'Wild Love (Rose Hill, #1)', 'Silver, Elsie', 'Wild Love', 'Elsie Silver', '9780349441627; 0349441626', 'high', 'yes', 'https://books.google.com/books/content?id=JT7bEAAAQBAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (61, 'Kiss of the Basilisk (Split or Swallow, #1)', 'Straube, Lindsay', 'Kiss of the Basilisk (Deluxe Edition)', 'Lindsay Straube', '1464247579; 9781464247576', 'high', 'yes', 'https://books.google.com/books/content?id=Pb_20AEACAAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (63, 'Metal Slinger (Fire & Metal, #1)', 'Schneider, Rachel', 'Metal Slinger', 'Rachel Schneider', '9798324986469', 'high', 'yes', 'https://books.google.com/books/content?id=25G10AEACAAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (64, 'The Things Gods Break (The Crucible, #2)', 'Owen, Abigail', 'The Things Gods Break', 'Abigail Owen', '9781649378538; 164937853X', 'high', 'yes', 'https://books.google.com/books/content?id=isk0EQAAQBAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (65, 'The Songbird & the Heart of Stone (Crowns of Nyaxia, #3)', 'Broadbent, Carissa', 'The Songbird and the Heart of Stone (Crowns of Nyaxia 3)', 'Carissa Broadbent', '9783646938777; 3646938773', 'high', 'no', 'https://books.google.com/books/content?id=uwcvEQAAQBAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (66, 'The Fallen & the Kiss of Dusk (Crowns of Nyaxia, #4)', 'Broadbent, Carissa', 'The Fallen & the Kiss of Dusk', 'Carissa Broadbent', '9781250367815; 1250367816', 'high', 'yes', 'https://books.google.com/books/content?id=fiIZEQAAQBAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (67, 'Silver Elite (Silver Elite, #1)', 'Francis, Dani', 'Silver Elite', 'Dani Francis', '9780593875469; 059387546X', 'high', 'yes', 'https://books.google.com/books/content?id=OyknEQAAQBAJ&printsec=frontcover&img=1&zoom=1&edge=curl&source=gbs_api'),
    (72, 'Reason to Believe (Legacy, #1)', 'Yarros, Rebecca', 'Reason to Believe', 'Rebecca Yarros', '1635765056; 9781635765052', 'high', 'yes', 'https://books.google.com/books/content?id=v9M1swEACAAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (73, 'Great and Precious Things', 'Yarros, Rebecca', 'Great And Precious Things', 'Rebecca Yarros', '1640638164; 9781640638167', 'high', 'yes', 'https://books.google.com/books/content?id=A9B_wgEACAAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (76, 'Eyes Turned Skyward (Flight & Glory, #2)', 'Yarros, Rebecca', 'Eyes Turned Skyward', 'Rebecca Yarros', '9781633751491; 163375149X', 'high', 'yes', 'https://books.google.com/books/content?id=zTNsBQAAQBAJ&printsec=frontcover&img=1&zoom=1&edge=curl&source=gbs_api'),
    (77, 'In the Likely Event', 'Yarros, Rebecca', 'In the Likely Event', 'Rebecca Yarros', '1662511558; 9781662511554', 'high', 'no', 'https://books.google.com/books/content?id=-TWSzwEACAAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (78, 'The Things We Leave Unfinished', 'Yarros, Rebecca', 'The Things We Leave Unfinished', 'Rebecca Yarros', '1682815668; 9781682815663', 'high', 'yes', 'https://books.google.com/books/content?id=aiyPzQEACAAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (79, 'The Never List (Never List, #1)', 'Presley, Jade', 'The Never List (Deluxe Limited Edition)', 'Jade Presley', '9781649377524; 1649377525', 'high', 'yes', 'https://books.google.com/books/content?id=29MLEQAAQBAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (80, 'The Last Letter', 'Yarros, Rebecca', 'The Last Letter', 'Rebecca Yarros', '1640635335; 9781640635333', 'high', 'yes', 'https://books.google.com/books/content?id=azdbtgEACAAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (81, 'To Bleed a Crystal Bloom (Crystal Bloom, #1)', 'Parker, Sarah A.', 'To Bleed a Crystal Bloom', 'Sarah A. Parker', '9783641328047; 3641328047', 'medium', 'no', 'https://books.google.com/books/content?id=FvrNEQAAQBAJ&printsec=frontcover&img=1&zoom=1&edge=curl&source=gbs_api'),
    (82, 'A Curse Carved in Bone (Saga of the Unfated, #2)', 'Jensen, Danielle L.', 'A Curse Carved in Bone', 'Danielle L. Jensen', '9780593599860; 0593599861', 'high', 'yes', 'https://books.google.com/books/content?id=QQQYEQAAQBAJ&printsec=frontcover&img=1&zoom=1&edge=curl&source=gbs_api'),
    (83, 'Wild Side (Rose Hill, #3)', 'Silver, Elsie', 'Wild Side', 'Elsie Silver', '9780349441665; 0349441669', 'high', 'yes', 'https://books.google.com/books/content?id=ZdsoEQAAQBAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (84, 'Deep End', 'Hazelwood, Ali', 'Deep End', 'Ali Hazelwood', '9780593641057; 0593641051', 'high', 'no', 'https://books.google.com/books/content?id=DP4FEQAAQBAJ&printsec=frontcover&img=1&zoom=1&edge=curl&source=gbs_api'),
    (85, 'Fearless (The Powerless Trilogy, #3)', 'Roberts, Lauren', 'Fearless', 'Lauren Roberts', '9781665955461; 1665955465', 'high', 'yes', 'https://books.google.com/books/content?id=mwYSEQAAQBAJ&printsec=frontcover&img=1&zoom=1&edge=curl&source=gbs_api'),
    (86, 'Brimstone (Fae & Alchemy, #2)', 'Hart, Callie', 'Brimstone (Deluxe Limited Edition)', 'Callie Hart', '1538774224; 9781538774229', 'high', 'yes', 'https://books.google.com/books/content?id=oMQG0QEACAAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (87, 'The Half King (The Half King, #1)', 'Landers, Melissa', 'The Half King', 'Melissa Landers', '0857506668; 9780857506665', 'high', 'yes', 'https://books.google.com/books/content?id=t_1q0AEACAAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (88, 'Beyond What is Given (Flight & Glory, #3)', 'Yarros, Rebecca', 'Beyond What is Given', 'Rebecca Yarros', '9781649375681; 1649375689', 'high', 'yes', 'https://books.google.com/books/content?id=0lCwEAAAQBAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (89, 'Variation', 'Yarros, Rebecca', 'Variation', 'Rebecca Yarros', '9798885799874', 'high', 'no', 'https://books.google.com/books/content?id=j4Wy0AEACAAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (90, 'Gideon the Ninth (The Locked Tomb, #1)', 'Muir, Tamsyn', 'Gideon the Ninth', 'Tamsyn Muir', '1250313198; 9781250313195', 'high', 'yes', 'https://books.google.com/books/content?id=a4MkvAEACAAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (91, 'Onyx Storm (The Empyrean, #3)', 'Yarros, Rebecca', 'Onyx Storm (Wing and Claw Collection)', 'Rebecca Yarros', '9781649374189; 1649374186', 'high', 'yes', 'https://books.google.com/books/content?id=ndj9EAAAQBAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (92, 'The Cruel Prince (The Folk of the Air, #1)', 'Black, Holly', 'The Cruel Prince', 'Holly Black', '0316310271; 9780316310277', 'high', 'yes', 'https://books.google.com/books/content?id=2dV3swEACAAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (93, 'The Wrath of the Fallen (Gods & Monsters, #4)', 'Nicole, Amber V.', 'The Wrath of the Fallen', 'Amber V. Nicole', '9781035414604; 1035414600', 'high', 'yes', 'https://books.google.com/books/content?id=2LUMEQAAQBAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (97, 'Midnight Sun (The Twilight Saga, #5)', 'Meyer, Stephenie', 'Midnight Sun', 'Stephenie Meyer', '031670704X; 9780316707046', 'high', 'yes', 'https://books.google.com/books/content?id=s1d5zgEACAAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (98, 'Throne of Secrets (Prince of Sin, #2)', 'Maniscalco, Kerri', 'Throne of Secrets', 'Kerri Maniscalco', '0316557544; 9780316557542', 'high', 'yes', 'https://books.google.com/books/content?id=P35u0AEACAAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (99, 'Quicksilver (Fae & Alchemy, #1)', 'Hart, Callie', 'Quicksilver', 'Callie Hart', '1538774194; 9781538774199', 'high', 'yes', 'https://books.google.com/books/content?id=Anjb0AEACAAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (100, 'The Bridge Kingdom (The Bridge Kingdom, #1)', 'Jensen, Danielle L.', 'The Bridge Kingdom', 'Danielle L. Jensen', '9780593975183; 0593975189', 'high', 'yes', 'https://books.google.com/books/content?id=mF8AEQAAQBAJ&printsec=frontcover&img=1&zoom=1&edge=curl&source=gbs_api'),
    (101, 'Broken Souls and Bones (Stonegate, #1)', 'Andrews, L.J.', 'Broken Souls and Bones', 'LJ Andrews', '9780593818671; 0593818679', 'high', 'yes', 'https://books.google.com/books/content?id=UyQaEQAAQBAJ&printsec=frontcover&img=1&zoom=1&edge=curl&source=gbs_api'),
    (107, 'A Touch of Ruin (Hades x Persephone Saga, #2)', 'St. Clair, Scarlett', 'A Touch of Ruin', 'Scarlett St. Clair', '9798637299126', 'high', 'yes', 'https://books.google.com/books/content?id=T1Z7zQEACAAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (108, 'Slaying the Vampire Conqueror (Crowns of Nyaxia, #2.5)', 'Broadbent, Carissa', 'Slaying the Vampire Conqueror', 'Carissa Broadbent', '1035051737; 9781035051731', 'high', 'yes', 'https://books.google.com/books/content?id=fX6I0AEACAAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (109, 'Shatter Me (Shatter Me, #1)', 'Mafi, Tahereh', 'Shatter Me', 'Tahereh Mafi', '0062085506; 9780062085504', 'high', 'yes', 'https://books.google.com/books/content?id=giXxsgEACAAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (110, 'Rain of Shadows and Endings (Legacy, #1)', 'Roehrich, Melissa K.', 'Rain of shadows and endings', 'Melissa K. Roehrich', '9788892748538; 889274853X', 'medium', 'no', 'https://books.google.com/books/content?id=h0KHEQAAQBAJ&printsec=frontcover&img=1&zoom=1&edge=curl&source=gbs_api'),
    (111, 'Storm of Secrets and Sorrow (Legacy, #2)', 'Roehrich, Melissa K.', 'Storm of secrets and sorrow', 'Melissa K. Roehrich', '9788892749412; 8892749412', 'medium', 'no', 'https://books.google.com/books/content?id=ZtDBEQAAQBAJ&printsec=frontcover&img=1&zoom=1&edge=curl&source=gbs_api'),
    (113, 'Bloodguard (Old Erth, #1)', 'Robson, Cecy', 'Bloodguard', 'Cecy Robson', '9781649374059; 1649374054', 'high', 'yes', 'https://books.google.com/books/content?id=C96DEAAAQBAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (114, 'Fall of Ruin and Wrath (Awakening, #1)', 'Armentrout, Jennifer L.', 'Fall of Ruin and Wrath', 'Jennifer L. Armentrout', '9781250750204; 1250750202', 'high', 'yes', 'https://books.google.com/books/content?id=hBXxEAAAQBAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (116, 'The Ballad of Falling Dragons (Moonfall, #2)', 'Parker, Sarah A.', 'The Ballad of Falling Dragons (The Moonfall Series, Book 2)', 'Sarah A. Parker', '9780008710354; 000871035X', 'high', 'yes', 'https://books.google.com/books/content?id=cyoWEQAAQBAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (119, 'The Games Gods Play (The Crucible, #1)', 'Owen, Abigail', 'The Games Gods Play (Deluxe Limited Edition)', 'Abigail Owen', '9781649376565; 1649376561', 'high', 'yes', 'https://books.google.com/books/content?id=VHfoEAAAQBAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (123, 'Twisted Love (Twisted, #1)', 'Huang, Ana', 'Twisted Love - Tome 1', 'Ana Huang', '9782755670530; 2755670533', 'medium', 'no', 'https://books.google.com/books/content?id=atLcEAAAQBAJ&printsec=frontcover&img=1&zoom=1&edge=curl&source=gbs_api'),
    (129, 'One Dark Window (The Shepherd King, #1)', 'Gillig, Rachel', 'One Dark Window', 'Rachel Gillig', '0316312487; 9780316312486', 'high', 'yes', 'https://books.google.com/books/content?id=Wdd_zgEACAAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (131, 'Daughter of the Drowned Empire (Drowned Empire, #1)', 'Mallis, Frankie Diane', 'Daughter of the Drowned Empire', 'Frankie Diane Mallis', '1957014016; 9781957014012', 'high', 'yes', 'https://books.google.com/books/content?id=ERm4zgEACAAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (136, 'Daughter of No Worlds (The War of Lost Hearts, #1)', 'Broadbent, Carissa', 'Daughter of No Worlds (War of Lost Hearts 1)', 'Carissa Broadbent', '9783646940367; 3646940360', 'high', 'no', 'https://books.google.com/books/content?id=2dVVEQAAQBAJ&printsec=frontcover&img=1&zoom=1&edge=curl&source=gbs_api'),
    (142, 'Empress of Fae (Blood of a Fae, #3)', 'Boleyn, Briar', 'Empress of Fae (Blood of a Fae, Book 3)', 'Briar Boleyn', '9780008860967; 0008860963', 'high', 'no', 'https://books.google.com/books/content?id=3X8sEgAAQBAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (158, 'A Fate Inked in Blood (Saga of the Unfated, #1)', 'Jensen, Danielle L.', 'A Fate Inked in Blood', 'Danielle L. Jensen', '9780593599839; 0593599837', 'high', 'yes', 'https://books.google.com/books/content?id=1qTNEAAAQBAJ&printsec=frontcover&img=1&zoom=1&edge=curl&source=gbs_api'),
    (161, 'Kingdom of the Wicked (Kingdom of the Wicked, #1)', 'Maniscalco, Kerri', 'Kingdom of the Wicked', 'Kerri Maniscalco', '0316428469; 9780316428460', 'high', 'yes', 'https://books.google.com/books/content?id=UWLBzAEACAAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (169, 'The War of Two Queens (Blood and Ash, #4)', 'Armentrout, Jennifer L.', 'The War of Two Queens', 'Jennifer L. Armentrout', '9781952457722; 1952457726', 'high', 'yes', 'https://books.google.com/books/content?id=OaA3EAAAQBAJ&printsec=frontcover&img=1&zoom=1&edge=curl&source=gbs_api'),
    (170, 'The Crown of Gilded Bones (Blood and Ash, #3)', 'Armentrout, Jennifer L.', 'The Crown of Gilded Bones', 'Jennifer L. Armentrout', '1952457254; 9781952457258', 'high', 'yes', 'https://books.google.com/books/content?id=Ww4NzgEACAAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (171, 'A Kingdom of Flesh and Fire (Blood and Ash, #2)', 'Armentrout, Jennifer L.', 'A Kingdom of Flesh and Fire', 'Jennifer L. Armentrout', '9781952457104; 1952457106', 'high', 'yes', 'https://books.google.com/books/content?id=itXtDwAAQBAJ&printsec=frontcover&img=1&zoom=1&edge=curl&source=gbs_api'),
    (174, 'The Ashes & the Star-Cursed King (Crowns of Nyaxia, #2)', 'Broadbent, Carissa', 'The Ashes and the Star-Cursed King (Crowns of Nyaxia 2)', 'Carissa Broadbent', '9783646938661; 3646938668', 'high', 'no', 'https://books.google.com/books/content?id=K7DfEAAAQBAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (179, 'Tower of Dawn (Throne of Glass, #6)', 'Maas, Sarah J.', 'Tower of Dawn', 'Sarah J. Maas', '9781639731046; 1639731040', 'high', 'yes', 'https://books.google.com/books/content?id=lCl-EAAAQBAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (182, 'House of Earth and Blood (Crescent City, #1)', 'Maas, Sarah J.', 'House of Earth and Blood', 'Sarah J. Maas', '9781635574043; 1635574048', 'high', 'yes', 'https://books.google.com/books/content?id=L5IyEAAAQBAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (183, 'Empire of Storms (Throne of Glass, #5)', 'Maas, Sarah J.', 'Empire of Storms', 'Sarah J. Maas', '9781639731022; 1639731024', 'high', 'yes', 'https://books.google.com/books/content?id=jCl-EAAAQBAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (188, 'A Court of Wings and Ruin (A Court of Thorns and Roses, #3)', 'Maas, Sarah J.', 'A Court of Wings and Ruin', 'Sarah J. Maas', '9781635575606; 1635575605', 'high', 'yes', 'https://books.google.com/books/content?id=NfhaEAAAQBAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (194, 'Demon in the Wood (Grishaverse, #0)', 'Bardugo, Leigh', 'Demon in the Wood Graphic Novel', 'Leigh Bardugo', '9781250624642; 1250624649', 'high', 'yes', 'https://books.google.com/books/content?id=sD1VEAAAQBAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (196, 'Rule of Wolves (King of Scars, #2)', 'Bardugo, Leigh', 'Rule of Wolves', 'Leigh Bardugo', '1510109188; 9781510109186', 'high', 'yes', 'https://books.google.com/books/content?id=987FzQEACAAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api'),
    (204, 'A Court of Thorns and Roses (A Court of Thorns and Roses, #1)', 'Maas, Sarah J.', 'A Court of Thorns and Roses', 'Sarah J. Maas', '9781635575569; 1635575567', 'high', 'yes', 'https://books.google.com/books/content?id=MfhaEAAAQBAJ&printsec=frontcover&img=1&zoom=1&source=gbs_api');

  select count(*) into expected_count from pg_temp.kats_google_books_cover_updates;

  select count(*) into missing_count
  from pg_temp.kats_google_books_cover_updates selected
  where not exists (
    select 1 from public.kats_library existing
    where existing.goodreads_row = selected.goodreads_row
      and lower(btrim(existing.book_title)) = lower(btrim(selected.book_title))
      and lower(btrim(coalesce(existing.book_author, ''))) =
          lower(btrim(selected.book_author))
  );

  if missing_count <> 0 then
    raise exception '% Kat Goodreads rows do not match title/author; no covers were applied', missing_count;
  end if;

  update public.kats_library existing
  set cover_url = selected.cover_url
  from pg_temp.kats_google_books_cover_updates selected
  where existing.goodreads_row = selected.goodreads_row
    and lower(btrim(existing.book_title)) = lower(btrim(selected.book_title))
    and lower(btrim(coalesce(existing.book_author, ''))) =
        lower(btrim(selected.book_author));

  get diagnostics updated_count = row_count;
  if updated_count <> expected_count then
    raise exception 'Expected to update % Kat books, but matched % rows; no covers were applied', expected_count, updated_count;
  end if;
end;
$$;
