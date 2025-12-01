Rails.logger.debug 'Clearing existing data...'
Borrowing.destroy_all
Book.destroy_all
User.destroy_all

Rails.logger.debug 'Creating Hogwarts Library Staff...'
User.create!(
  email: 'irma.pince@hogwarts.edu',
  password: 'hogwarts123',
  name: 'Madam Irma Pince',
  role: :librarian
)

Rails.logger.debug 'Creating Hogwarts Students...'
harry = User.create!(
  email: 'harry.potter@hogwarts.edu',
  password: 'hogwarts123',
  name: 'Harry Potter',
  role: :member
)

hermione = User.create!(
  email: 'hermione.granger@hogwarts.edu',
  password: 'hogwarts123',
  name: 'Hermione Granger',
  role: :member
)

ron = User.create!(
  email: 'ron.weasley@hogwarts.edu',
  password: 'hogwarts123',
  name: 'Ron Weasley',
  role: :member
)

User.create!(
  email: 'draco.malfoy@hogwarts.edu',
  password: 'hogwarts123',
  name: 'Draco Malfoy',
  role: :member
)

User.create!(
  email: 'luna.lovegood@hogwarts.edu',
  password: 'hogwarts123',
  name: 'Luna Lovegood',
  role: :member
)

neville = User.create!(
  email: 'neville.longbottom@hogwarts.edu',
  password: 'hogwarts123',
  name: 'Neville Longbottom',
  role: :member
)

Rails.logger.debug 'Stocking the Hogwarts Library...'
books_data = [
  {
    title: 'Fantastic Beasts and Where to Find Them',
    author: 'Newt Scamander',
    genre: 'Magizoology',
    isbn: '9780545850568',
    total_copies: 5
  },
  {
    title: 'Quidditch Through the Ages',
    author: 'Kennilworthy Whisp',
    genre: 'Sports',
    isbn: '9780545850575',
    total_copies: 4
  },
  {
    title: 'The Tales of Beedle the Bard',
    author: 'Beedle the Bard',
    genre: 'Fiction',
    isbn: '9780545850582',
    total_copies: 3
  },
  {
    title: 'Hogwarts: A History',
    author: 'Bathilda Bagshot',
    genre: 'History',
    isbn: '9780545850599',
    total_copies: 6
  },
  {
    title: 'Advanced Potion-Making',
    author: 'Libatius Borage',
    genre: 'Potions',
    isbn: '9780545850605',
    total_copies: 8
  },
  {
    title: 'The Standard Book of Spells, Grade 1',
    author: 'Miranda Goshawk',
    genre: 'Charms',
    isbn: '9780545850612',
    total_copies: 15
  },
  {
    title: 'A History of Magic',
    author: 'Bathilda Bagshot',
    genre: 'History',
    isbn: '9780545850629',
    total_copies: 7
  },
  {
    title: 'Magical Drafts and Potions',
    author: 'Arsenius Jigger',
    genre: 'Potions',
    isbn: '9780545850636',
    total_copies: 10
  },
  {
    title: 'One Thousand Magical Herbs and Fungi',
    author: 'Phyllida Spore',
    genre: 'Herbology',
    isbn: '9780545850643',
    total_copies: 6
  },
  {
    title: 'The Dark Forces: A Guide to Self-Protection',
    author: 'Quentin Trimble',
    genre: 'Defense Against the Dark Arts',
    isbn: '9780545850650',
    total_copies: 12
  },
  {
    title: 'Moste Potente Potions',
    author: 'Phineas Bourne',
    genre: 'Potions (Restricted)',
    isbn: '9780545850667',
    total_copies: 2
  },
  {
    title: 'Secrets of the Darkest Art',
    author: 'Owle Bullock',
    genre: 'Dark Arts (Restricted)',
    isbn: '9780545850674',
    total_copies: 1
  },
  {
    title: 'The Monster Book of Monsters',
    author: 'Edwardus Lima',
    genre: 'Magizoology',
    isbn: '9780545850681',
    total_copies: 3
  },
  {
    title: 'Unfogging the Future',
    author: 'Cassandra Vablatsky',
    genre: 'Divination',
    isbn: '9780545850698',
    total_copies: 5
  },
  {
    title: 'Defensive Magical Theory',
    author: 'Wilbert Slinkhard',
    genre: 'Defense Against the Dark Arts',
    isbn: '9780545850704',
    total_copies: 20
  }
]

books = books_data.map do |data|
  Book.create!(data.merge(available_copies: data[:total_copies]))
end

Rails.logger.debug 'Creating borrowing records...'

hogwarts_history = books.find { |b| b.title == 'Hogwarts: A History' }
moste_potente = books.find { |b| b.title == 'Moste Potente Potions' }
dark_forces = books.find { |b| b.title == 'The Dark Forces: A Guide to Self-Protection' }
herbs_fungi = books.find { |b| b.title == 'One Thousand Magical Herbs and Fungi' }
quidditch = books.find { |b| b.title == 'Quidditch Through the Ages' }

Borrowing.create!(
  user: hermione,
  book: hogwarts_history,
  borrowed_at: 5.days.ago,
  due_date: 9.days.from_now
)
hogwarts_history.decrement!(:available_copies)

Borrowing.create!(
  user: hermione,
  book: moste_potente,
  borrowed_at: 20.days.ago,
  due_date: 6.days.ago
)
moste_potente.decrement!(:available_copies)

Borrowing.create!(
  user: harry,
  book: dark_forces,
  borrowed_at: 3.days.ago,
  due_date: 11.days.from_now
)
dark_forces.decrement!(:available_copies)

Borrowing.create!(
  user: neville,
  book: herbs_fungi,
  borrowed_at: 7.days.ago,
  due_date: 7.days.from_now
)
herbs_fungi.decrement!(:available_copies)

Borrowing.create!(
  user: ron,
  book: quidditch,
  borrowed_at: 30.days.ago,
  due_date: 16.days.ago,
  returned_at: 14.days.ago
)

Rails.logger.debug ''
Rails.logger.debug '=' * 50
Rails.logger.debug 'Hogwarts Library Setup Complete!'
Rails.logger.debug '=' * 50
Rails.logger.debug ''
Rails.logger.debug { "Users created: #{User.count}" }
Rails.logger.debug { "  - Librarians: #{User.librarian.count}" }
Rails.logger.debug { "  - Members: #{User.member.count}" }
Rails.logger.debug ''
Rails.logger.debug { "Books in collection: #{Book.count}" }
Rails.logger.debug { "Active borrowings: #{Borrowing.active.count}" }
Rails.logger.debug { "Overdue books: #{Borrowing.overdue.count}" }
Rails.logger.debug ''
Rails.logger.debug 'Login credentials:'
Rails.logger.debug '  Librarian: irma.pince@hogwarts.edu / hogwarts123'
Rails.logger.debug '  Student:   harry.potter@hogwarts.edu / hogwarts123'
Rails.logger.debug '=' * 50
