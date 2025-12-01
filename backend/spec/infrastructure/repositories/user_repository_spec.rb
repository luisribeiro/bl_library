require 'rails_helper'

RSpec.describe Infrastructure::Repositories::UserRepository do
  subject(:repository) { described_class.new }

  describe '#find' do
    context 'when user exists' do
      let(:user_record) { create(:user) }

      it 'returns the user entity' do
        result = repository.find(user_record.id)

        expect(result).to be_a(Domain::Entities::User)
        expect(result.id).to eq(user_record.id)
        expect(result.email).to eq(user_record.email)
        expect(result.name).to eq(user_record.name)
      end
    end

    context 'when user does not exist' do
      it 'returns nil' do
        result = repository.find(0)

        expect(result).to be_nil
      end
    end
  end

  describe '#find_by_email' do
    context 'when user with email exists' do
      let(:user_record) { create(:user, email: 'harry@hogwarts.edu') }

      before { user_record }

      it 'returns the user entity' do
        result = repository.find_by_email('harry@hogwarts.edu')

        expect(result).to be_a(Domain::Entities::User)
        expect(result.email).to eq('harry@hogwarts.edu')
      end
    end

    context 'when user with email does not exist' do
      it 'returns nil' do
        result = repository.find_by_email('nonexistent@hogwarts.edu')

        expect(result).to be_nil
      end
    end
  end

  describe '#save' do
    context 'when updating an existing user' do
      let!(:existing_user) { create(:user, name: 'Old Name') }
      let(:user_entity) do
        Domain::Entities::User.new(
          id: existing_user.id,
          email: existing_user.email,
          name: 'Updated Name',
          role: existing_user.role
        )
      end

      it 'updates the user and returns updated entity' do
        result = repository.save(user_entity)

        expect(result.name).to eq('Updated Name')
      end

      it 'does not create a new record' do
        expect { repository.save(user_entity) }.not_to change(User, :count)
      end

      it 'persists the changes to database' do
        repository.save(user_entity)

        existing_user.reload
        expect(existing_user.name).to eq('Updated Name')
      end
    end
  end

  describe '#members_with_overdue_books' do
    let(:member_with_overdue) { create(:user, :member) }
    let(:member_without_overdue) { create(:user, :member) }
    let(:librarian) { create(:user, :librarian) }

    before do
      create(:borrowing, :overdue, user: member_with_overdue)
      create(:borrowing, user: member_without_overdue, due_date: 5.days.from_now)
      create(:borrowing, :overdue, user: librarian)
    end

    it 'returns only members with overdue books' do
      result = repository.members_with_overdue_books

      expect(result.size).to eq(1)
      expect(result.first.id).to eq(member_with_overdue.id)
    end

    it 'returns user entities' do
      result = repository.members_with_overdue_books

      expect(result).to all(be_a(Domain::Entities::User))
    end

    context 'when member has returned overdue book' do
      before do
        create(:borrowing, :overdue, :returned, user: member_without_overdue)
      end

      it 'does not include member with returned overdue book' do
        result = repository.members_with_overdue_books

        expect(result.map(&:id)).not_to include(member_without_overdue.id)
      end
    end

    context 'when member has multiple overdue books' do
      before do
        create_list(:borrowing, 2, :overdue, user: member_with_overdue)
      end

      it 'returns the member only once' do
        result = repository.members_with_overdue_books

        expect(result.count { |u| u.id == member_with_overdue.id }).to eq(1)
      end
    end
  end

  describe '#all' do
    before do
      create_list(:user, 5, :member)
      create_list(:user, 2, :librarian)
    end

    it 'returns all users with pagination metadata' do
      result = repository.all(page: 1, per_page: 3)

      expect(result).to be_a(Hash)
      expect(result).to include(:users, :total, :page, :per_page, :total_pages)
      expect(result[:users].length).to eq(3)
      expect(result[:total]).to eq(7)
      expect(result[:page]).to eq(1)
      expect(result[:per_page]).to eq(3)
    end

    it 'returns user entities' do
      result = repository.all(page: 1, per_page: 10)

      expect(result[:users]).to all(be_a(Domain::Entities::User))
    end

    it 'orders users by name' do
      create(:user, name: 'Zebra User')
      create(:user, name: 'Alpha User')

      result = repository.all(page: 1, per_page: 10)

      names = result[:users].map(&:name)
      expect(names.first).to eq('Alpha User')
      expect(names.last).to eq('Zebra User')
    end

    context 'with pagination' do
      it 'returns correct page' do
        result = repository.all(page: 2, per_page: 3)

        expect(result[:page]).to eq(2)
        expect(result[:users].length).to eq(3)
      end

      it 'calculates total pages correctly' do
        result = repository.all(page: 1, per_page: 3)

        expect(result[:total_pages]).to eq(3)
      end
    end

    context 'with role filter' do
      it 'filters by member role' do
        result = repository.all(page: 1, per_page: 10, role: 'member')

        expect(result[:users].length).to eq(5)
        expect(result[:total]).to eq(5)
        expect(result[:users]).to all(be_member)
      end

      it 'filters by librarian role' do
        result = repository.all(page: 1, per_page: 10, role: 'librarian')

        expect(result[:users].length).to eq(2)
        expect(result[:total]).to eq(2)
        expect(result[:users]).to all(be_librarian)
      end

      it 'returns all users when role is nil' do
        result = repository.all(page: 1, per_page: 10, role: nil)

        expect(result[:total]).to eq(7)
      end
    end
  end

  describe '#delete' do
    let!(:user_to_delete) { create(:user) }

    it 'deletes the user' do
      expect { repository.delete(user_to_delete.id) }.to change(User, :count).by(-1)
    end

    it 'does not raise error when user exists' do
      expect { repository.delete(user_to_delete.id) }.not_to raise_error
    end

    context 'when user does not exist' do
      it 'raises error' do
        expect { repository.delete(999_999) }.to raise_error(ActiveRecord::RecordNotFound)
      end
    end
  end
end
