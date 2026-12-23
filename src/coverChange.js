export function createCoverChange(book, coverUrl) {
  return {
    changes: {
      cover_url: coverUrl,
      cover_file_name: null,
    },
    undo: {
      cover_url: book.cover_url ?? null,
      cover_file_name: book.cover_file_name ?? null,
    },
  }
}
