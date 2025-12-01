require 'rails_helper'

RSpec.describe Infrastructure::Repositories::BorrowingRepository do
  subject(:repository) { described_class.new }

  let(:user) { create(:user) }
  let(:book) { create(:book) }

  describe '#find' do
    context 'when borrowing exists' do
      let(:borrowing_record) { create(:borrowing, user: user, book: book) }

      it 'returns the borrowing entity' do
        result = repository.find(borrowing_record.id)

        expect(result).to be_a(Domain::Entities::Borrowing)
        expect(result.id).to eq(borrowing_record.id)
        expect(result.user_id).to eq(user.id)
        expect(result.book_id).to eq(book.id)
      end
    end

    context 'when borrowing does not exist' do
      it 'returns nil' do
        result = repository.find(0)

        expect(result).to be_nil
      end
    end
  end

  describe '#find_active_by_user_and_book' do
    context 'when active borrowing exists' do
      let!(:active_borrowing) { create(:borrowing, user: user, book: book, returned_at: nil) }

      it 'returns the borrowing entity' do
        result = repository.find_active_by_user_and_book(user_id: user.id, book_id: book.id)

        expect(result).to be_a(Domain::Entities::Borrowing)
        expect(result.id).to eq(active_borrowing.id)
      end
    end

    context 'when borrowing is returned' do
      before do
        create(:borrowing, :returned, user: user, book: book)
      end

      it 'returns nil' do
        result = repository.find_active_by_user_and_book(user_id: user.id, book_id: book.id)

        expect(result).to be_nil
      end
    end

    context 'when no borrowing exists' do
      it 'returns nil' do
        result = repository.find_active_by_user_and_book(user_id: user.id, book_id: book.id)

        expect(result).to be_nil
      end
    end
  end

  describe '#save' do
    context 'when creating a new borrowing' do
      let(:borrowing_entity) do
        Domain::Entities::Borrowing.new(
          user_id: user.id,
          book_id: book.id,
          borrowed_at: Time.current,
          due_date: 14.days.from_now
        )
      end

      it 'creates the borrowing and returns entity with id' do
        result = repository.save(borrowing_entity)

        expect(result).to be_a(Domain::Entities::Borrowing)
        expect(result.id).to be_present
        expect(result.user_id).to eq(user.id)
        expect(result.book_id).to eq(book.id)
      end

      it 'persists the borrowing to database' do
        expect { repository.save(borrowing_entity) }.to change(Borrowing, :count).by(1)
      end
    end

    context 'when updating an existing borrowing' do
      let!(:existing_borrowing) { create(:borrowing, user: user, book: book) }
      let(:borrowing_entity) do
        Domain::Entities::Borrowing.new(
          id: existing_borrowing.id,
          user_id: existing_borrowing.user_id,
          book_id: existing_borrowing.book_id,
          borrowed_at: existing_borrowing.borrowed_at,
          due_date: existing_borrowing.due_date,
          returned_at: Time.current
        )
      end

      it 'updates the borrowing and returns updated entity' do
        result = repository.save(borrowing_entity)

        expect(result.returned_at).to be_present
      end

      it 'does not create a new record' do
        expect { repository.save(borrowing_entity) }.not_to change(Borrowing, :count)
      end
    end
  end

  describe '#active_count' do
    before do
      create_list(:borrowing, 3, returned_at: nil)
      create_list(:borrowing, 2, :returned)
    end

    it 'returns count of active borrowings' do
      expect(repository.active_count).to eq(3)
    end
  end

  describe '#due_today_count' do
    before do
      create_list(:borrowing, 2, :due_today)
      create(:borrowing, due_date: 5.days.from_now)
    end

    it 'returns count of borrowings due today' do
      expect(repository.due_today_count).to eq(2)
    end
  end

  describe '#overdue_count' do
    before do
      create_list(:borrowing, 4, :overdue)
      create(:borrowing, due_date: 5.days.from_now)
    end

    it 'returns count of overdue borrowings' do
      expect(repository.overdue_count).to eq(4)
    end
  end

  describe '#user_borrowings' do
    let(:other_user) { create(:user) }

    before do
      create_list(:borrowing, 2, user: user, returned_at: nil)
      create(:borrowing, :returned, user: user)
      create(:borrowing, user: other_user)
    end

    it 'returns only borrowings for the specified user' do
      result = repository.user_borrowings(user_id: user.id, status: nil, page: 1, per_page: 20)

      expect(result[:borrowings].size).to eq(3)
      expect(result[:borrowings]).to all(be_a(Domain::Entities::Borrowing))
      expect(result[:borrowings].map(&:user_id)).to all(eq(user.id))
    end

    context 'with status filter' do
      context 'when filtering by active' do
        it 'returns only active borrowings' do
          result = repository.user_borrowings(user_id: user.id, status: 'active', page: 1, per_page: 20)

          expect(result[:borrowings].size).to eq(2)
          expect(result[:borrowings]).to all(satisfy(&:active?))
        end
      end

      context 'when filtering by returned' do
        it 'returns only returned borrowings' do
          result = repository.user_borrowings(user_id: user.id, status: 'returned', page: 1, per_page: 20)

          expect(result[:borrowings].size).to eq(1)
          expect(result[:borrowings]).to all(satisfy { |b| !b.active? })
        end
      end

      context 'when filtering by overdue' do
        before do
          create(:borrowing, :overdue, user: user)
        end

        it 'returns only overdue borrowings' do
          result = repository.user_borrowings(user_id: user.id, status: 'overdue', page: 1, per_page: 20)

          expect(result[:borrowings].size).to eq(1)
          expect(result[:borrowings]).to all(satisfy(&:overdue?))
        end
      end
    end

    it 'includes book information' do
      result = repository.user_borrowings(user_id: user.id, status: nil, page: 1, per_page: 20)

      expect(result[:borrowings].first).to respond_to(:book_title)
      expect(result[:borrowings].first).to respond_to(:book_author)
    end

    it 'returns pagination information' do
      result = repository.user_borrowings(user_id: user.id, status: nil, page: 1, per_page: 20)

      expect(result).to include(
        total: 3,
        page: 1,
        per_page: 20,
        total_pages: 1
      )
    end
  end

  describe '#all_borrowings' do
    before do
      create_list(:borrowing, 3)
      create_list(:borrowing, 2, :returned)
    end

    it 'returns all borrowings' do
      result = repository.all_borrowings(status: nil, page: 1, per_page: 20)

      expect(result[:borrowings].size).to eq(5)
      expect(result[:borrowings]).to all(be_a(Domain::Entities::Borrowing))
    end

    context 'with status filter' do
      context 'when filtering by active' do
        it 'returns only active borrowings' do
          result = repository.all_borrowings(status: 'active', page: 1, per_page: 20)

          expect(result[:borrowings].size).to eq(3)
        end
      end

      context 'when filtering by returned' do
        it 'returns only returned borrowings' do
          result = repository.all_borrowings(status: 'returned', page: 1, per_page: 20)

          expect(result[:borrowings].size).to eq(2)
        end
      end
    end

    it 'includes user and book information' do
      result = repository.all_borrowings(status: nil, page: 1, per_page: 20)

      borrowing = result[:borrowings].first
      expect(borrowing).to respond_to(:book_title)
      expect(borrowing).to respond_to(:book_author)
      expect(borrowing).to respond_to(:user)
      expect(borrowing.user).to include(:id, :name, :email)
    end

    it 'returns pagination information' do
      result = repository.all_borrowings(status: nil, page: 1, per_page: 2)

      expect(result).to include(
        total: 5,
        page: 1,
        per_page: 2,
        total_pages: 3
      )
    end
  end

  describe '#active_borrowings?' do
    context 'when user has active borrowings' do
      before do
        create(:borrowing, user: user, returned_at: nil)
      end

      it 'returns true' do
        expect(repository.active_borrowings?(user_id: user.id)).to be true
      end
    end

    context 'when user has only returned borrowings' do
      before do
        create(:borrowing, :returned, user: user)
      end

      it 'returns false' do
        expect(repository.active_borrowings?(user_id: user.id)).to be false
      end
    end

    context 'when user has no borrowings' do
      it 'returns false' do
        expect(repository.active_borrowings?(user_id: user.id)).to be false
      end
    end

    context 'when other user has active borrowings' do
      let(:other_user) { create(:user) }

      before do
        create(:borrowing, user: other_user, returned_at: nil)
      end

      it 'returns false for the user without borrowings' do
        expect(repository.active_borrowings?(user_id: user.id)).to be false
      end
    end
  end
end
