import test from 'node:test'
import assert from 'node:assert/strict'
import { createCoverChange } from '../src/coverChange.js'

test('Google Books cover change can restore the prior URL and uploaded filename', () => {
  const change = createCoverChange({
    cover_url: 'https://example.test/old-cover.jpg',
    cover_file_name: 'uploaded-cover.jpg',
  }, 'https://books.google.test/new-cover.jpg')

  assert.deepEqual(change.changes, {
    cover_url: 'https://books.google.test/new-cover.jpg',
    cover_file_name: null,
  })
  assert.deepEqual(change.undo, {
    cover_url: 'https://example.test/old-cover.jpg',
    cover_file_name: 'uploaded-cover.jpg',
  })
})

test('cover undo restores empty prior values as null', () => {
  const change = createCoverChange({}, 'https://books.google.test/new-cover.jpg')

  assert.deepEqual(change.undo, {
    cover_url: null,
    cover_file_name: null,
  })
})
