import { useEffect, useMemo, useRef, useState } from 'react'
import { Cover } from './Library'
import './Library.css'

const booksPerShelf = 12

function getSpineColor(title) {
  let hue = 0
  for (const character of title) {
    hue = (hue * 31 + character.charCodeAt(0)) % 360
  }
  return `hsl(${hue} 42% 34%)`
}

function getSpineHeight(index, title) {
  let hash = index
  for (const character of title) hash = (hash * 31 + character.charCodeAt(0)) % 997
  return 156 + (hash % 47)
}

function BookOpening({ book, onClose, onOpenDetails }) {
  const closeButton = useRef(null)

  useEffect(() => {
    closeButton.current?.focus()
    const onKeyDown = (event) => {
      if (event.key === 'Escape') onClose()
    }
    window.addEventListener('keydown', onKeyDown)
    return () => window.removeEventListener('keydown', onKeyDown)
  }, [onClose])

  const valueRange =
    book.estimated_value_min != null || book.estimated_value_max != null
      ? `$${book.estimated_value_min ?? 0}–$${book.estimated_value_max ?? 0}`
      : 'Not set'

  return (
    <div className="book-opening-overlay" onMouseDown={onClose}>
      <section
        className="book-opening-dialog"
        role="dialog"
        aria-modal="true"
        aria-labelledby="book-opening-title"
        onMouseDown={(event) => event.stopPropagation()}
      >
        <button
          ref={closeButton}
          type="button"
          className="book-opening-close"
          onClick={onClose}
          aria-label="Close book"
        >
          ×
        </button>
        <div className="book-opening-scene">
          <div className="book-opening-pages">
            <article className="book-page book-page-left">
              <p className="book-page-eyebrow">From your library</p>
              <h2 id="book-opening-title">{book.book_title}</h2>
              <p className="book-page-author">{book.book_author || 'Unknown author'}</p>
              <dl className="book-facts">
                <div><dt>Status</dt><dd>{book.status || 'unread'}</dd></div>
                {book.format && <div><dt>Format</dt><dd>{book.format}</dd></div>}
                {book.pages && <div><dt>Pages</dt><dd>{book.pages}</dd></div>}
                {book.chapter_count && <div><dt>Chapters</dt><dd>{book.chapter_count}</dd></div>}
                {book.avg_rating && (
                  <div><dt>Goodreads rating</dt><dd>★ {Number(book.avg_rating).toFixed(2)}</dd></div>
                )}
                {(book.isbn13 || book.isbn) && (
                  <div><dt>ISBN</dt><dd>{book.isbn13 || book.isbn}</dd></div>
                )}
              </dl>
              {book.shelves?.length > 0 && (
                <p className="book-page-shelves">{book.shelves.join(' · ')}</p>
              )}
            </article>
            <article className="book-page book-page-right">
              <p className="book-page-eyebrow">The story</p>
              <h3>About this book</h3>
              <p className="book-page-summary">
                {book.book_summary || 'No description has been added for this book yet.'}
              </p>
              <div className="book-page-notes">
                <h3>Your notes</h3>
                <p>{book.book_notes || 'No personal notes yet.'}</p>
              </div>
              <p className="book-page-value">Estimated value: {valueRange}</p>
              <button
                type="button"
                className="book-opening-details"
                onClick={() => onOpenDetails(book)}
              >
                Open full book details
              </button>
            </article>
          </div>
          <div
            className="book-opening-cover"
            style={{
              backgroundColor: getSpineColor(book.book_title),
              '--book-cover-image': book.cover_url ? `url("${book.cover_url}")` : 'none',
            }}
            aria-hidden="true"
          >
            <div className="book-opening-cover-front">
              <Cover
                book={{ title: book.book_title, cover_url: book.cover_url }}
                className="book-opening-cover-image"
              />
              <span>{book.book_title}</span>
            </div>
            <div className="book-opening-cover-inside">Your book</div>
          </div>
        </div>
        <p className="book-opening-hint">Click outside the book or press Escape to close.</p>
      </section>
    </div>
  )
}

export default function Bookshelf({ books, onOpenDetails }) {
  const [openedBook, setOpenedBook] = useState(null)
  const shelves = useMemo(() => {
    const ordered = [...books].sort((a, b) => a.book_title.localeCompare(b.book_title))
    const rows = []
    for (let index = 0; index < ordered.length; index += booksPerShelf) {
      rows.push(ordered.slice(index, index + booksPerShelf))
    }
    return rows
  }, [books])

  return (
    <section className="bookshelf-view" aria-label="Bookshelf">
      <div className="bookshelf-heading">
        <h3>Your bookshelf</h3>
        <p>{books.length} {books.length === 1 ? 'book' : 'books'}</p>
      </div>
      {books.length === 0 ? (
        <p className="muted bookshelf-empty">Add books to see them on your bookshelf.</p>
      ) : (
        <div className="bookshelf">
          {shelves.map((shelf, shelfIndex) => (
            <div className="bookshelf-row" key={`shelf-${shelfIndex}`}>
              <div className="bookshelf-books">
                {shelf.map((book, bookIndex) => {
                  const height = getSpineHeight(shelfIndex * booksPerShelf + bookIndex, book.book_title)
                  return (
                    <button
                      type="button"
                      key={book.book_id}
                      className="bookshelf-spine"
                      onClick={() => setOpenedBook(book)}
                      aria-label={`Open ${book.book_title} by ${book.book_author || 'unknown author'}`}
                      style={{
                        height: `${height}px`,
                        backgroundColor: getSpineColor(book.book_title),
                        '--spine-cover-image': book.cover_url ? `url("${book.cover_url}")` : 'none',
                      }}
                    >
                      <span className="bookshelf-spine-title">{book.book_title}</span>
                      <span className="bookshelf-spine-author">{book.book_author}</span>
                    </button>
                  )
                })}
              </div>
              <div className="bookshelf-wood" aria-hidden="true" />
            </div>
          ))}
        </div>
      )}
      {openedBook && (
        <BookOpening
          book={openedBook}
          onClose={() => setOpenedBook(null)}
          onOpenDetails={(book) => {
            setOpenedBook(null)
            onOpenDetails(book)
          }}
        />
      )}
    </section>
  )
}
