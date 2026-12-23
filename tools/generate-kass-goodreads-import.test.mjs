import test from 'node:test';
import assert from 'node:assert/strict';
import {
  normalizeAuthor,
  parseCsv,
  parseGoodreadsDate,
  prepareImport,
  renderExcludedRowsCsv,
  renderSql,
} from './generate-kass-goodreads-import.mjs';

const headers = [
  'Title', 'Series', 'Series Number', 'Author', 'ISBN', 'ISBN13', 'ASIN',
  'Pages', 'Avg Rating', 'Num Ratings', 'Date Pub', 'Date Pub (ed.)',
  'My Rating', 'Review', 'Read Count', 'Date Started', 'Date Read',
  'Date Added', 'Owned', 'Format', 'Original Title Format',
];

function csvRow(values) {
  return headers.map((header) => {
    const value = values[header] ?? '';
    return /[",\r\n]/u.test(value) ? `"${value.replace(/"/gu, '""')}"` : value;
  }).join(',');
}

test('CSV parsing handles quoted commas and keeps review text out of parsed records', () => {
  const row = csvRow({
    Title: 'The Book, Revisited',
    Author: 'Doe, Jane',
    Review: 'PRIVATE REVIEW TEXT',
  });
  const [record] = parseCsv(`${headers.join(',')}\r\n${row}\r\n`);

  assert.equal(record.Title, 'The Book, Revisited');
  assert.equal(record.Author, 'Doe, Jane');
  assert.equal('Review' in record, false);
  assert.equal(JSON.stringify(record).includes('PRIVATE REVIEW TEXT'), false);
});

test('CSV parser rejects rows whose cells do not align with the headers', () => {
  assert.throws(
    () => parseCsv(`${headers.join(',')}\n"One","Two"\n`),
    /has 2 cells; expected 21/u,
  );
});

test('strict date and author normalization preserve only unambiguous values', () => {
  assert.equal(parseGoodreadsDate('Oct 01, 2019'), '2019-10-01');
  assert.equal(parseGoodreadsDate('Apr 0 2010'), null);
  assert.equal(parseGoodreadsDate('1818'), null);
  assert.equal(normalizeAuthor('Maas, Sarah J.'), 'sarah j maas');
  assert.equal(normalizeAuthor('Sarah J. Maas'), 'sarah j maas');
});

test('row preparation omits damaged fields and retains separate editions by source row', () => {
  const sourceRows = parseCsv([
    headers.join(','),
    csvRow({
      Title: 'Safe Title',
      Author: 'Doe, Jane',
      ISBN: '1593081154',
      Pages: '223',
      'Avg Rating': '3.90',
      'Date Pub (ed.)': 'Jan 3 2005',
      'My Rating': '0, really liked it',
      Review: 'PRIVATE REVIEW TEXT',
      'Read Count': '1',
      Format: 'Paperback',
    }),
    csvRow({
      Title: 'Unsafe Q Title',
      Author: 'Doe, Jane',
      ISBN: 'not-an-isbn',
      Pages: 'Q 232',
      'Avg Rating': 'pp 3.9',
      'Date Pub (ed.)': 'Apr 0 2010',
      'My Rating': 'really liked it',
      Review: 'ANOTHER PRIVATE REVIEW',
      'Read Count': '1',
      Format: 'aperback',
    }),
    csvRow({
      Title: 'Safe Title',
      Author: 'Doe, Jane',
      ISBN13: '9781593081157',
      Pages: '240',
      'Avg Rating': '4.1',
      'Date Pub (ed.)': 'Oct 01, 2019',
      'Read Count': '0',
      'Date Started': 'Feb 14, 2018',
      'Date Read': 'not set',
      'Date Added': 'Oct 01, 2019',
      Format: 'Hardcover',
    }),
  ].join('\n'));

  const seeds = [{ title: 'Unrelated Seed', author: 'A. Writer' }];
  const prepared = prepareImport(sourceRows, seeds);
  const [first, second] = prepared.records;

  assert.equal(prepared.records.length, 2);
  assert.equal(prepared.excludedTitles, 1);
  assert.equal(first.sourceRow, 2);
  assert.equal(first.pages, 223);
  assert.equal(first.averageRating, 3.9);
  assert.equal(first.publicationDate, '2005-01-03');
  assert.equal(first.status, 'read');
  assert.equal(first.myRating, null);
  assert.equal(second.sourceRow, 4);
  assert.equal(second.status, 'reading');
  assert.equal(prepared.fields.myRating, 0);
});

test('rendered SQL is owner-scoped, guards the seed inventory, and omits review text', () => {
  const sourceRows = parseCsv([
    headers.join(','),
    csvRow({
      Title: 'Safe Title',
      Author: 'Doe, Jane',
      Review: 'PRIVATE REVIEW TEXT',
      Pages: '223',
    }),
  ].join('\n'));
  const seeds = [{ title: 'Seed One', author: 'Writer, A.' }];
  const sql = renderSql(prepareImport(sourceRows, seeds), seeds);

  assert.match(sql, /matching_users <> 1/u);
  assert.match(sql, /library_key = 'kass'/u);
  assert.match(sql, /update public\.kass_library/u);
  assert.match(sql, /on conflict \(user_id, goodreads_row\)/u);
  assert.doesNotMatch(sql, /PRIVATE REVIEW TEXT/u);
  assert.doesNotMatch(sql, /update public\.(?:books|kats_library)/u);
});

test('excluded-row report records source rows, raw titles, and reasons without review text', () => {
  const sourceRows = parseCsv([
    headers.join(','),
    csvRow({
      Title: 'The Last S Light',
      Author: 'Stone, C.L.',
      Review: 'PRIVATE REVIEW TEXT',
    }),
  ].join('\n'));
  const prepared = prepareImport(sourceRows, []);
  const report = renderExcludedRowsCsv(prepared.excludedRecords);

  assert.equal(prepared.excludedRecords.length, 1);
  assert.equal(prepared.excludedRecords[0].sourceRow, 2);
  assert.equal(prepared.excludedRecords[0].title, 'The Last S Light');
  assert.equal(prepared.excludedRecords[0].reason, 'isolated uppercase letter fragment');
  assert.match(report, /source_row,title,reason\n2,The Last S Light,isolated uppercase letter fragment/u);
  assert.doesNotMatch(report, /PRIVATE REVIEW TEXT/u);
});
