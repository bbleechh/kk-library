import { readFile, writeFile } from 'node:fs/promises';
import { dirname, resolve } from 'node:path';
import { fileURLToPath } from 'node:url';

const repoRoot = resolve(dirname(fileURLToPath(import.meta.url)), '..');
const defaultOutput = resolve(
  repoRoot,
  '.github',
  'workflows',
  'supabase',
  'import-kass-goodreads-p2-to-p7.sql',
);
const defaultExclusionsOutput = resolve(repoRoot, 'data', 'kass-goodreads-excluded-records.csv');

const requiredColumns = [
  'Title',
  'Author',
  'ISBN',
  'ISBN13',
  'ASIN',
  'Pages',
  'Avg Rating',
  'Date Pub (ed.)',
  'My Rating',
  'Read Count',
  'Date Started',
  'Date Read',
  'Date Added',
  'Format',
  'Review',
];

const mappedColumns = requiredColumns.filter((column) => column !== 'Review');

const acceptedFormats = new Set([
  'Audible Audio',
  'Audio CD',
  'ebook',
  'Hardcover',
  'Kindle Edition',
  'Library Binding',
  'Mass Market Paperback',
  'Paperback',
  'Unknown Binding',
  'Webcomic',
  'Webpage',
]);

const monthNumbers = new Map([
  ['jan', 1], ['january', 1],
  ['feb', 2], ['february', 2],
  ['mar', 3], ['march', 3],
  ['apr', 4], ['april', 4],
  ['may', 5],
  ['jun', 6], ['june', 6],
  ['jul', 7], ['july', 7],
  ['aug', 8], ['august', 8],
  ['sep', 9], ['sept', 9], ['september', 9],
  ['oct', 10], ['october', 10],
  ['nov', 11], ['november', 11],
  ['dec', 12], ['december', 12],
]);

function parseCsvRows(text) {
  const rows = [];
  let row = [];
  let field = '';
  let inQuotes = false;
  let afterQuote = false;

  const finishField = () => {
    row.push(field);
    field = '';
    afterQuote = false;
  };
  const finishRow = () => {
    finishField();
    if (row.some((cell) => cell.length > 0)) rows.push(row);
    row = [];
  };

  for (let index = 0; index < text.length; index += 1) {
    const character = text[index];

    if (inQuotes) {
      if (character === '"') {
        if (text[index + 1] === '"') {
          field += '"';
          index += 1;
        } else {
          inQuotes = false;
          afterQuote = true;
        }
      } else if (character === '\r' || character === '\n') {
        if (character === '\r' && text[index + 1] === '\n') index += 1;
        field += '\n';
      } else {
        field += character;
      }
      continue;
    }

    if (afterQuote) {
      if (character === ',') {
        finishField();
      } else if (character === '\r' || character === '\n') {
        if (character === '\r' && text[index + 1] === '\n') index += 1;
        finishRow();
      } else if (character !== ' ' && character !== '\t') {
        throw new Error(`Unexpected character after a quoted CSV field at record ${rows.length + 1}`);
      }
      continue;
    }

    if (character === '"') {
      if (field.length !== 0) {
        throw new Error(`Unexpected quote in CSV record ${rows.length + 1}, field ${row.length + 1}`);
      }
      inQuotes = true;
    } else if (character === ',') {
      finishField();
    } else if (character === '\r' || character === '\n') {
      if (character === '\r' && text[index + 1] === '\n') index += 1;
      finishRow();
    } else {
      field += character;
    }
  }

  if (inQuotes) throw new Error('Unclosed quoted field at end of CSV input');
  if (field.length > 0 || row.length > 0 || afterQuote) finishRow();
  return rows;
}

export function parseCsv(text) {
  const rows = parseCsvRows(text);
  if (rows.length === 0) throw new Error('The CSV is empty');

  const headers = rows[0].map((header, index) => (
    index === 0 ? header.replace(/^\uFEFF/u, '').trim() : header.trim()
  ));
  const columnIndexes = new Map(headers.map((header, index) => [header, index]));

  for (const requiredColumn of requiredColumns) {
    if (!columnIndexes.has(requiredColumn)) {
      throw new Error(`The CSV is missing the required "${requiredColumn}" column`);
    }
  }

  const records = [];
  for (const [index, cells] of rows.slice(1).entries()) {
    if (cells.length !== headers.length) {
      throw new Error(`CSV record ${index + 2} has ${cells.length} cells; expected ${headers.length}`);
    }

    const record = { sourceRow: index + 2 };
    for (const column of mappedColumns) {
      record[column] = cells[columnIndexes.get(column)];
    }
    records.push(record);
  }
  return records;
}

function trimmed(value) {
  return typeof value === 'string' ? value.trim() : '';
}

function containsControlCharacters(value) {
  return [...value].some((character) => {
    const code = character.codePointAt(0);
    return code < 0x20 || code === 0x7f;
  });
}

function getTitleIssue(value) {
  const title = trimmed(value);
  if (!title) return 'missing title';
  if (title.includes('\uFFFD') || containsControlCharacters(title)) return 'control or replacement character';
  if (title.includes('*')) return 'asterisk in title';

  const singleCapitalTokens = title.matchAll(/(^|[^\p{L}\p{N}.])(\p{Lu})(?=$|[^\p{L}\p{N}.])/gu);
  for (const match of singleCapitalTokens) {
    const letter = match[2];
    const start = match.index + match[1].length;
    if (start === 0 || letter === 'A' || letter === 'I') continue;
    return 'isolated uppercase letter fragment';
  }
  return null;
}

function validTitle(value) {
  return getTitleIssue(value) === null;
}

function validAuthor(value) {
  const author = trimmed(value);
  if (!author || author.toUpperCase() === 'NOT A BOOK') return false;
  if (author.includes('\uFFFD') || containsControlCharacters(author) || /\d/u.test(author) || !/^\p{Lu}/u.test(author)) {
    return false;
  }

  const commaIndex = author.indexOf(',');
  if (commaIndex !== -1 && !/^\p{Lu}/u.test(author.slice(commaIndex + 1).trim())) {
    return false;
  }
  return true;
}

function validIsbn10(value) {
  const isbn = trimmed(value);
  if (!/^\d{9}[\dX]$/iu.test(isbn)) return false;
  return [...isbn.toUpperCase()].reduce(
    (sum, character, index) => sum + (10 - index) * (character === 'X' ? 10 : Number(character)),
    0,
  ) % 11 === 0;
}

function validIsbn13(value) {
  const isbn = trimmed(value);
  if (!/^97[89]\d{10}$/u.test(isbn)) return false;
  const checksum = [...isbn].reduce(
    (sum, digit, index) => sum + Number(digit) * (index % 2 === 0 ? 1 : 3),
    0,
  );
  return checksum % 10 === 0;
}

function parsePositiveInteger(value, { allowZero = false, maximum = Number.MAX_SAFE_INTEGER } = {}) {
  const text = trimmed(value);
  if (!/^(?:0|[1-9]\d*)$/u.test(text)) return null;
  const number = Number(text);
  if ((!allowZero && number === 0) || number > maximum) return null;
  return number;
}

function parseAverageRating(value) {
  const text = trimmed(value);
  if (!/^(?:0|[1-4](?:\.\d{1,2})?|5(?:\.0{1,2})?)$/u.test(text)) return null;
  return Number(text);
}

export function parseGoodreadsDate(value) {
  const text = trimmed(value);
  let year;
  let month;
  let day;

  const iso = text.match(/^(\d{4})-(\d{2})-(\d{2})$/u);
  if (iso) {
    [, year, month, day] = iso;
  } else {
    const named = text.match(/^([A-Za-z]+)\s+(\d{1,2}),?\s+(\d{4})$/u);
    if (!named) return null;
    month = monthNumbers.get(named[1].toLowerCase());
    if (!month) return null;
    day = named[2];
    year = named[3];
  }

  const y = Number(year);
  const m = Number(month);
  const d = Number(day);
  const date = new Date(Date.UTC(y, m - 1, d));
  if (
    y < 1
    || m < 1
    || m > 12
    || d < 1
    || date.getUTCFullYear() !== y
    || date.getUTCMonth() !== m - 1
    || date.getUTCDate() !== d
  ) {
    return null;
  }
  return `${String(y).padStart(4, '0')}-${String(m).padStart(2, '0')}-${String(d).padStart(2, '0')}`;
}

function normalizeTitle(value) {
  return trimmed(value).replace(/\s+/gu, ' ').toLowerCase();
}

export function normalizeAuthor(value) {
  const author = trimmed(value).replace(/^([^,]+),\s*(.+)$/u, '$2 $1');
  return author.replace(/[.\s]+/gu, ' ').trim().toLowerCase();
}

function makeSqlRecord(source) {
  if (!validTitle(source.Title)) return null;

  const author = validAuthor(source.Author) ? trimmed(source.Author) : null;
  const isbn = validIsbn10(source.ISBN) ? trimmed(source.ISBN).toUpperCase() : null;
  const isbn13 = validIsbn13(source.ISBN13) ? trimmed(source.ISBN13) : null;
  const asinText = trimmed(source.ASIN);
  const asin = /^[A-Za-z0-9]{10}$/u.test(asinText) ? asinText.toUpperCase() : null;
  const pages = parsePositiveInteger(source.Pages, { maximum: 10000 });
  const averageRating = parseAverageRating(source['Avg Rating']);
  const publicationDate = parseGoodreadsDate(source['Date Pub (ed.)']);
  const startedDate = parseGoodreadsDate(source['Date Started']);
  const readDate = parseGoodreadsDate(source['Date Read']);
  const addedDate = parseGoodreadsDate(source['Date Added']);
  const readCount = parsePositiveInteger(source['Read Count'], { allowZero: true });
  const formatText = trimmed(source.Format);
  const format = acceptedFormats.has(formatText) ? formatText : null;
  const status = readDate || (readCount !== null && readCount > 0)
    ? 'read'
    : startedDate
      ? 'reading'
      : 'unread';
  const ratingText = trimmed(source['My Rating']);
  const myRating = /^[1-5]$/u.test(ratingText) ? Number(ratingText) : null;

  return {
    sourceRow: source.sourceRow,
    title: trimmed(source.Title),
    author,
    isbn,
    isbn13,
    asin,
    pages,
    averageRating,
    publicationDate,
    startedDate,
    readDate,
    addedDate,
    format,
    status,
    myRating,
  };
}

function parseSeedRows(text) {
  const rows = parseCsvRows(text);
  if (rows.length < 2) throw new Error('The Kass seed inventory is empty');
  const headers = rows[0].map((header, index) => (
    index === 0 ? header.replace(/^\uFEFF/u, '').trim() : header.trim()
  ));
  const titleIndex = headers.indexOf('title');
  const authorIndex = headers.indexOf('author');
  if (titleIndex === -1 || authorIndex === -1) {
    throw new Error('The Kass seed inventory must contain title and author columns');
  }

  const seeds = rows.slice(1).map((cells, index) => {
    if (cells.length !== headers.length) {
      throw new Error(`Kass seed row ${index + 2} has an unexpected number of cells`);
    }
    return { title: trimmed(cells[titleIndex]), author: trimmed(cells[authorIndex]) || null };
  });
  const uniquePairs = new Set(seeds.map((seed) => `${normalizeTitle(seed.title)}\u0000${normalizeAuthor(seed.author)}`));
  if (seeds.length !== 48 || uniquePairs.size !== 48) {
    throw new Error(`Expected 48 unique Kass seed books; found ${seeds.length} rows and ${uniquePairs.size} pairs`);
  }
  return seeds;
}

export function prepareImport(sourceRows, seeds) {
  const records = sourceRows.map(makeSqlRecord).filter(Boolean);
  const excludedRecords = sourceRows.flatMap((source) => {
    const reason = getTitleIssue(source.Title);
    return reason
      ? [{ sourceRow: source.sourceRow, title: source.Title, reason }]
      : [];
  });
  const seedPairs = new Set(
    seeds.map((seed) => `${normalizeTitle(seed.title)}\u0000${normalizeAuthor(seed.author)}`),
  );
  const sourcePairCounts = new Map();
  for (const record of records) {
    if (record.author) {
      const key = `${normalizeTitle(record.title)}\u0000${normalizeAuthor(record.author)}`;
      sourcePairCounts.set(key, (sourcePairCounts.get(key) ?? 0) + 1);
    }
  }
  const repeatedGroups = [...sourcePairCounts.values()].filter((count) => count > 1).length;
  const overlaps = records.filter((record) => (
    record.author
    && seedPairs.has(`${normalizeTitle(record.title)}\u0000${normalizeAuthor(record.author)}`)
  )).length;

  const fields = {
    title: records.length,
    author: records.filter((record) => record.author).length,
    isbn: records.filter((record) => record.isbn).length,
    isbn13: records.filter((record) => record.isbn13).length,
    asin: records.filter((record) => record.asin).length,
    pages: records.filter((record) => record.pages !== null).length,
    avgRating: records.filter((record) => record.averageRating !== null).length,
    datePub: records.filter((record) => record.publicationDate).length,
    dateStarted: records.filter((record) => record.startedDate).length,
    bookReadAt: records.filter((record) => record.readDate).length,
    dateAdded: records.filter((record) => record.addedDate).length,
    format: records.filter((record) => record.format).length,
    myRating: records.filter((record) => record.myRating !== null).length,
  };

  return {
    records,
    excludedRecords,
    fields,
    sourceRows: sourceRows.length,
    excludedTitles: excludedRecords.length,
    overlaps,
    repeatedGroups,
  };
}

function csvCell(value) {
  const text = String(value ?? '');
  return /[",\r\n]/u.test(text) ? `"${text.replace(/"/gu, '""')}"` : text;
}

export function renderExcludedRowsCsv(excludedRecords) {
  return [
    'source_row,title,reason',
    ...excludedRecords.map(({ sourceRow, title, reason }) => (
      [sourceRow, title, reason].map(csvCell).join(',')
    )),
    '',
  ].join('\n');
}

function sqlLiteral(value, type) {
  if (value === null || value === undefined) return `NULL::${type}`;
  if (typeof value === 'number') return `${value}::${type}`;
  return `'${String(value).replace(/'/gu, "''")}'::${type}`;
}

function sqlNormalizeAuthor(expression) {
  return `regexp_replace(regexp_replace(lower(btrim(coalesce(${expression}, ''))), '^([^,]+),[[:space:]]*(.+)$', '\\2 \\1'), '[[:space:].]+', ' ', 'g')`;
}

export function renderSql(importData, seeds) {
  const columns = [
    ['goodreads_row', 'integer', (row) => row.sourceRow],
    ['book_title', 'text', (row) => row.title],
    ['book_author', 'text', (row) => row.author],
    ['isbn', 'text', (row) => row.isbn],
    ['isbn13', 'text', (row) => row.isbn13],
    ['asin', 'text', (row) => row.asin],
    ['pages', 'integer', (row) => row.pages],
    ['avg_rating', 'numeric', (row) => row.averageRating],
    ['date_pub', 'date', (row) => row.publicationDate],
    ['date_started', 'date', (row) => row.startedDate],
    ['book_read_at', 'date', (row) => row.readDate],
    ['goodreads_date_added', 'date', (row) => row.addedDate],
    ['format', 'text', (row) => row.format],
    ['status', 'text', (row) => row.status],
  ];

  const sql = [];
  sql.push(
    '-- Partial Goodreads import for KK (Kass), generated from the supplied CSV.',
    '-- Replace KASS_ACCOUNT_EMAIL with the exact existing Supabase Auth email.',
    '-- Run the complete script after schema.sql, kats-library-schema.sql, and',
    '-- assign-library-owners.sql. Do not execute selected fragments.',
    '--',
    '-- Schema decision: retain public.kass_library, the existing owner-scoped',
    '-- per-user edition/library table used by the app and protected by RLS.',
    '-- A normalized public.books + user_books model is preferable for a shared',
    '-- de-duplicated catalogue, but it does not represent per-user editions and',
    '-- Goodreads-specific identifiers here. Migrating now risks cross-account',
    '-- catalogue changes, so this import makes no schema or catalogue changes.',
    '--',
    `-- Source rows: ${importData.sourceRows}; accepted title records: ${importData.records.length};`,
    `-- excluded rows with untrusted titles: ${importData.excludedTitles}; exact seed overlaps: ${importData.overlaps};`,
    `-- repeated title/author groups retained as separate Goodreads rows: ${importData.repeatedGroups}.`,
    '-- Valid field counts:',
    `-- title ${importData.fields.title}; author ${importData.fields.author}; isbn ${importData.fields.isbn};`,
    `-- isbn13 ${importData.fields.isbn13}; asin ${importData.fields.asin}; pages ${importData.fields.pages};`,
    `-- avg_rating ${importData.fields.avgRating}; date_pub ${importData.fields.datePub};`,
    `-- date_started ${importData.fields.dateStarted}; book_read_at ${importData.fields.bookReadAt};`,
    `-- goodreads_date_added ${importData.fields.dateAdded}; format ${importData.fields.format};`,
    `-- my_rating ${importData.fields.myRating} (no valid numeric values in the source).`,
    '-- Review text, series fields, rating counts, ownership counts, and original-title',
    '-- formatting are omitted. Invalid or ambiguous individual values become NULL.',
    '-- date_pub uses only complete Date Pub (ed.) values; year-only dates are omitted.',
    '-- Existing rows receive only missing bibliographic metadata; their personal',
    '-- status, dates, ratings, shelves, notes, values, and titles are never changed.',
    '',
    'begin;',
    '',
    'create temporary table kass_import_target (',
    '  user_id uuid primary key',
    ') on commit drop;',
    '',
    'create temporary table kass_goodreads_staging (',
    '  goodreads_row integer primary key,',
    '  book_title text not null,',
    '  book_author text,',
    '  isbn text,',
    '  isbn13 text,',
    '  asin text,',
    '  pages integer,',
    '  avg_rating numeric(3,2),',
    '  date_pub date,',
    '  date_started date,',
    '  book_read_at date,',
    '  goodreads_date_added date,',
    '  format text,',
    "  status text not null check (status in ('unread','reading','read'))",
    ') on commit drop;',
    '',
    'insert into kass_goodreads_staging (',
    `  ${columns.map(([name]) => name).join(', ')}`,
    ') values',
  );

  for (const [index, record] of importData.records.entries()) {
    const tuple = columns.map(([, type, value]) => sqlLiteral(value(record), type));
    sql.push(`  (${tuple.join(', ')})${index === importData.records.length - 1 ? ';' : ','}`);
  }

  sql.push(
    '',
    'create temporary table kass_expected_seed (',
    '  book_title text not null,',
    '  book_author text',
    ') on commit drop;',
    '',
    'insert into kass_expected_seed (book_title, book_author) values',
  );
  for (const [index, seed] of seeds.entries()) {
    sql.push(
      `  (${sqlLiteral(seed.title, 'text')}, ${sqlLiteral(seed.author, 'text')})${index === seeds.length - 1 ? ';' : ','}`,
    );
  }

  sql.push(
    '',
    'do $$',
    'declare',
    '  matching_users integer;',
    '  target_user_id uuid;',
    '  seed_count integer;',
    '  overlap_count integer;',
    'begin',
    "  if btrim('KASS_ACCOUNT_EMAIL') = '' then",
    "    raise exception 'Replace KASS_ACCOUNT_EMAIL with KK''s exact Supabase Auth email';",
    '  end if;',
    '',
    '  select count(*) into matching_users',
    '  from auth.users',
    "  where lower(email) = lower('KASS_ACCOUNT_EMAIL');",
    '',
    '  if matching_users <> 1 then',
    "    raise exception 'KASS_ACCOUNT_EMAIL must match exactly one Auth user';",
    '  end if;',
    '',
    '  select id into target_user_id',
    '  from auth.users',
    "  where lower(email) = lower('KASS_ACCOUNT_EMAIL');",
    '',
    "  if not exists (select 1 from public.profiles where id = target_user_id and library_key = 'kass') then",
    "    raise exception 'The matched Auth user must have a profile assigned to the kass library';",
    '  end if;',
    '',
    '  insert into kass_import_target (user_id) values (target_user_id);',
    '',
    '  select count(*) into seed_count from kass_expected_seed;',
    '  if seed_count <> 48 then',
    "    raise exception 'Expected exactly 48 protected Kass seed pairs, found %', seed_count;",
    '  end if;',
    '',
    '  if exists (',
    '    select 1',
    '    from kass_expected_seed expected',
    '    left join public.kass_library existing',
    '      on existing.user_id = target_user_id',
    '     and lower(btrim(existing.book_title)) = lower(btrim(expected.book_title))',
    `     and ${sqlNormalizeAuthor('existing.book_author')} = ${sqlNormalizeAuthor('expected.book_author')}`,
    '    group by expected.book_title, expected.book_author',
    '    having count(existing.book_id) <> 1',
    '  ) then',
    "    raise exception 'All 48 original Kass seed books must exist exactly once before import';",
    '  end if;',
    '',
    '  select count(*) into overlap_count',
    '  from kass_goodreads_staging incoming',
    '  join kass_expected_seed expected',
    '    on lower(btrim(incoming.book_title)) = lower(btrim(expected.book_title))',
    `   and ${sqlNormalizeAuthor('incoming.book_author')} = ${sqlNormalizeAuthor('expected.book_author')};`,
    '',
    `  if overlap_count <> ${importData.overlaps} then`,
    `    raise exception 'Expected ${importData.overlaps} exact CSV overlaps with the Kass seed inventory, found %', overlap_count;`,
    '  end if;',
    '',
    '  if exists (',
    '    select 1',
    '    from kass_goodreads_staging incoming',
    '    join kass_expected_seed expected',
    '      on lower(btrim(incoming.book_title)) = lower(btrim(expected.book_title))',
    '    where incoming.book_author is null',
    '      and nullif(btrim(expected.book_author), \'\') is not null',
    '  ) then',
    "    raise exception 'A Goodreads row has a protected Kass title but an untrusted author; resolve it before importing';",
    '  end if;',
    '',
    '  if exists (',
    '    select 1',
    '    from kass_goodreads_staging incoming',
    '    join public.kass_library existing',
    '      on existing.user_id = target_user_id',
    '     and existing.goodreads_row = incoming.goodreads_row',
    '    where lower(btrim(existing.book_title)) <> lower(btrim(incoming.book_title))',
    '  ) then',
    "    raise exception 'A Goodreads source row number already belongs to a different Kass title';",
    '  end if;',
    'end;',
    '$$;',
    '',
    'create temporary table kass_import_merge_map (',
    '  goodreads_row integer primary key,',
    '  book_id bigint not null unique',
    ') on commit drop;',
    '',
    'with source_rows as (',
    '  select incoming.*,',
    '         lower(btrim(incoming.book_title)) as title_key,',
    `         ${sqlNormalizeAuthor('incoming.book_author')} as author_key,`,
    '         count(*) over (',
    '           partition by lower(btrim(incoming.book_title)),',
    `                        ${sqlNormalizeAuthor('incoming.book_author')}`,
    '         ) as source_pair_count',
    '  from kass_goodreads_staging incoming',
    '), candidates as (',
    '  select incoming.goodreads_row,',
    '         incoming.source_pair_count,',
    '         incoming.title_key,',
    '         incoming.author_key,',
    '         existing.book_id,',
    '         (',
    '           (incoming.isbn is not null and incoming.isbn in (existing.isbn, existing.isbn13))',
    '           or (incoming.isbn13 is not null and incoming.isbn13 in (existing.isbn, existing.isbn13))',
    '         ) as identifiers_match,',
    '         (incoming.isbn is not null or incoming.isbn13 is not null) as source_has_isbn,',
    '         (existing.isbn is not null or existing.isbn13 is not null) as existing_has_isbn',
    '  from source_rows incoming',
    '  join kass_import_target target on true',
    '  join public.kass_library existing',
    '    on existing.user_id = target.user_id',
    '   and lower(btrim(existing.book_title)) = incoming.title_key',
    `   and ${sqlNormalizeAuthor('existing.book_author')} = incoming.author_key`,
    '   and (existing.goodreads_row is null or existing.goodreads_row = incoming.goodreads_row)',
    '), ranked as (',
    '  select candidates.*,',
    '         count(*) over (partition by goodreads_row) as pair_match_count,',
    '         count(*) filter (where identifiers_match) over (partition by goodreads_row) as id_match_count,',
    '         count(*) filter (where identifiers_match) over (partition by title_key, author_key) as pair_id_match_count',
    '  from candidates',
    ')',
    'insert into kass_import_merge_map (goodreads_row, book_id)',
    'select goodreads_row, book_id',
    'from ranked',
    'where (identifiers_match and id_match_count = 1 and pair_id_match_count = 1)',
    '   or (source_pair_count = 1 and pair_match_count = 1',
    '       and not (source_has_isbn and existing_has_isbn and not identifiers_match));',
    '',
    'do $$',
    'declare',
    '  merged_rows integer;',
    '  inserted_rows integer;',
    'begin',
    '  update public.kass_library existing',
    '  set goodreads_row = coalesce(existing.goodreads_row, incoming.goodreads_row),',
    "      isbn = coalesce(nullif(btrim(existing.isbn), ''), incoming.isbn),",
    "      isbn13 = coalesce(nullif(btrim(existing.isbn13), ''), incoming.isbn13),",
    "      asin = coalesce(nullif(btrim(existing.asin), ''), incoming.asin),",
    '      pages = coalesce(existing.pages, incoming.pages),',
    '      avg_rating = coalesce(existing.avg_rating, incoming.avg_rating),',
    '      date_pub = coalesce(existing.date_pub, incoming.date_pub),',
    "      format = coalesce(nullif(btrim(existing.format), ''), incoming.format)",
    '  from kass_import_merge_map matched',
    '  join kass_goodreads_staging incoming using (goodreads_row)',
    '  join kass_import_target target on true',
    '  where existing.book_id = matched.book_id',
    '    and existing.user_id = target.user_id',
    '    and (existing.goodreads_row is null or existing.goodreads_row = incoming.goodreads_row);',
    '  get diagnostics merged_rows = row_count;',
    '',
    '  insert into public.kass_library (',
    '    user_id, goodreads_row, book_title, book_author, isbn, isbn13, asin, pages,',
    '    avg_rating, date_pub, date_started, book_read_at, goodreads_date_added,',
    '    format, status',
    '  )',
    '  select target.user_id, incoming.goodreads_row, incoming.book_title, incoming.book_author,',
    '         incoming.isbn, incoming.isbn13, incoming.asin, incoming.pages,',
    '         incoming.avg_rating, incoming.date_pub, incoming.date_started,',
    '         incoming.book_read_at, incoming.goodreads_date_added, incoming.format, incoming.status',
    '  from kass_goodreads_staging incoming',
    '  join kass_import_target target on true',
    '  where not exists (',
    '    select 1 from kass_import_merge_map matched',
    '    where matched.goodreads_row = incoming.goodreads_row',
    '  )',
    '  on conflict (user_id, goodreads_row) where goodreads_row is not null do nothing;',
    '  get diagnostics inserted_rows = row_count;',
    '',
    "  raise notice 'Kass Goodreads import complete: % existing rows received missing bibliographic fields; % new rows inserted; existing personal fields were preserved',",
    '    merged_rows, inserted_rows;',
    'end;',
    '$$;',
    '',
    'commit;',
    '',
  );

  return sql.join('\n');
}

async function main() {
  const [, , sourcePath, outputPath, exclusionsOutputPath] = process.argv;
  if (!sourcePath) {
    throw new Error('Usage: node tools/generate-kass-goodreads-import.mjs <source.csv> [output.sql]');
  }

  const sourceText = await readFile(resolve(sourcePath), 'utf8');
  const seedText = await readFile(resolve(repoRoot, 'data', 'book-titles.csv'), 'utf8');
  const sourceRows = parseCsv(sourceText);
  const seeds = parseSeedRows(seedText);
  const importData = prepareImport(sourceRows, seeds);
  const sql = renderSql(importData, seeds);
  await writeFile(resolve(outputPath ?? defaultOutput), sql, 'utf8');
  await writeFile(
    resolve(exclusionsOutputPath ?? defaultExclusionsOutput),
    renderExcludedRowsCsv(importData.excludedRecords),
    'utf8',
  );

  process.stdout.write(
    `Generated ${importData.records.length} record rows from ${importData.sourceRows} CSV rows `
    + `(${importData.excludedTitles} titles excluded); ${importData.overlaps} protected seed overlaps; `
    + `${importData.repeatedGroups} repeated title/author groups retained.\n`,
  );
  const reasonCounts = new Map();
  for (const record of importData.excludedRecords) {
    reasonCounts.set(record.reason, (reasonCounts.get(record.reason) ?? 0) + 1);
  }
  process.stdout.write(
    `Excluded-title reasons: ${[...reasonCounts].map(([reason, count]) => `${reason}=${count}`).join(', ')}\n`,
  );
  process.stdout.write(
    `Included values: ${Object.entries(importData.fields).map(([field, count]) => `${field}=${count}`).join(', ')}\n`,
  );
}

if (process.argv[1] && resolve(process.argv[1]) === fileURLToPath(import.meta.url)) {
  main().catch((error) => {
    process.stderr.write(`${error.message}\n`);
    process.exitCode = 1;
  });
}
