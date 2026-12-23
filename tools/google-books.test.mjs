import assert from 'node:assert/strict'
import test from 'node:test'
import {
  findGoogleBooksCovers,
  getGoogleBooksQueries,
  mapGoogleBooksResponse,
} from '../src/googleBooks.js'

test('Google Books searches by ISBN before title and author', () => {
  assert.deepEqual(getGoogleBooksQueries({
    isbn13: '978-1-234-56789-0',
    isbn: '1-234-56789-X',
    book_title: 'Example Book',
    book_author: 'A. Writer',
  }), [
    'isbn:9781234567890',
    'isbn:123456789X',
    'intitle:Example Book inauthor:A. Writer',
  ])
})

test('only secure Google-hosted thumbnail URLs are offered', () => {
  const results = mapGoogleBooksResponse({
    items: [
      {
        id: 'good',
        volumeInfo: {
          title: 'Book with cover',
          imageLinks: {
            extraLarge: 'https://example.com/unsafe-cover.jpg',
            thumbnail: 'http://books.google.com/books/content?id=good',
          },
        },
      },
      {
        id: 'bad',
        volumeInfo: {
          title: 'Untrusted cover',
          imageLinks: { thumbnail: 'https://example.com/cover.jpg' },
        },
      },
    ],
  })
  assert.equal(results.length, 1)
  assert.equal(results[0].thumbnail, 'https://books.google.com/books/content?id=good')
})

test('cover selection prefers the highest available Google Books image size and falls back', () => {
  const results = mapGoogleBooksResponse({
    items: [
      {
        id: 'best-quality',
        volumeInfo: {
          imageLinks: {
            smallThumbnail: 'https://books.google.com/cover-small-thumbnail.jpg',
            thumbnail: 'https://books.google.com/cover-thumbnail.jpg',
            small: 'https://books.google.com/cover-small.jpg',
            medium: 'https://books.google.com/cover-medium.jpg',
            large: 'https://books.google.com/cover-large.jpg',
            extraLarge: 'https://books.google.com/cover-extra-large.jpg',
          },
        },
      },
      {
        id: 'fallback',
        volumeInfo: {
          imageLinks: { thumbnail: 'https://books.google.com/cover-thumbnail.jpg' },
        },
      },
    ],
  })

  assert.equal(results[0].thumbnail, 'https://books.google.com/cover-extra-large.jpg')
  assert.equal(results[1].thumbnail, 'https://books.google.com/cover-thumbnail.jpg')
})

test('lookup falls back from ISBN to title and returns only results with covers', async () => {
  const requestedUrls = []
  const fetcher = async (url) => {
    requestedUrls.push(new URL(url))
    if (requestedUrls.length === 1) {
      return { ok: true, json: async () => ({ items: [] }) }
    }
    return {
      ok: true,
      json: async () => ({
        items: [{
          id: 'volume-id',
          volumeInfo: {
            title: 'Example Book',
            authors: ['A. Writer'],
            imageLinks: { smallThumbnail: 'https://books.google.com/cover.jpg' },
          },
        }],
      }),
    }
  }
  const results = await findGoogleBooksCovers(
    { isbn13: '9781234567890', book_title: 'Example Book', book_author: 'A. Writer' },
    'test-api-key',
    fetcher
  )
  assert.equal(requestedUrls.length, 2)
  assert.equal(requestedUrls[0].searchParams.get('q'), 'isbn:9781234567890')
  assert.equal(requestedUrls[1].searchParams.get('q'), 'intitle:Example Book inauthor:A. Writer')
  assert.equal(requestedUrls[0].searchParams.get('key'), 'test-api-key')
  assert.equal(results[0].id, 'volume-id')
  assert.equal(results[0].authors[0], 'A. Writer')
})

test('lookup requires an API key before making a request', async () => {
  await assert.rejects(
    findGoogleBooksCovers({ book_title: 'Example Book' }, ''),
    /Google Books is not configured/
  )
})
