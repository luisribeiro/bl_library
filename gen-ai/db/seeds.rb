harry = User.create!(
  name: 'Harry Potter',
  email: 'harry.potter@hogwarts.com',
  password: 'password123',
  password_confirmation: 'password123',
  confirmed_at: Time.current
)

hermione = User.create!(
  name: 'Hermione Granger',
  email: 'hermione.granger@hogwarts.com',
  password: 'password123',
  password_confirmation: 'password123',
  confirmed_at: Time.current
)

ron = User.create!(
  name: 'Ron Weasley',
  email: 'ron.weasley@hogwarts.com',
  password: 'password123',
  password_confirmation: 'password123',
  confirmed_at: Time.current
)

Task.create!(
  title: 'Study Defense Against the Dark Arts',
  description: 'Prepare for the upcoming exam on Patronus charm',
  status: 'todo',
  due_date: Date.today + 7.days,
  user: harry
)

Task.create!(
  title: 'Practice Quidditch',
  description: 'Training session for the upcoming match against Slytherin',
  status: 'doing',
  due_date: Date.today + 3.days,
  user: harry
)

Task.create!(
  title: 'Research Time-Turners',
  description: 'Gather information for the time travel project',
  status: 'doing',
  due_date: Date.today + 14.days,
  user: hermione
)

Task.create!(
  title: 'Complete Potions Essay',
  description: 'Write 12 inches on the properties of Wolfsbane potion',
  status: 'done',
  due_date: Date.today - 2.days,
  user: hermione
)

Task.create!(
  title: 'Study for Charms Exam',
  description: 'Review all spells from the semester',
  status: 'todo',
  due_date: Date.today + 10.days,
  user: ron
)

Task.create!(
  title: 'Help with Quidditch Strategy',
  description: 'Discuss tactics with team members',
  status: 'doing',
  due_date: Date.today + 5.days,
  user: ron
)

