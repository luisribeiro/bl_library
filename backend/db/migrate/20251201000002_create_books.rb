class CreateBooks < ActiveRecord::Migration[8.0]
  def change
    enable_extension 'pg_trgm'

    create_table :books do |t|
      t.string :title, null: false
      t.string :author, null: false
      t.string :genre, null: false
      t.string :isbn, null: false
      t.integer :total_copies, null: false, default: 1
      t.integer :available_copies, null: false, default: 1

      t.timestamps
    end

    add_index :books, :isbn, unique: true
    add_index :books, :title, using: :gin, opclass: :gin_trgm_ops, name: 'index_books_on_title_trgm'
    add_index :books, :author, using: :gin, opclass: :gin_trgm_ops, name: 'index_books_on_author_trgm'
    add_index :books, :genre, using: :gin, opclass: :gin_trgm_ops, name: 'index_books_on_genre_trgm'
  end
end

