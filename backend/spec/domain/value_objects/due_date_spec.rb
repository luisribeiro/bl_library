require 'rails_helper'

RSpec.describe Domain::ValueObjects::DueDate do
  describe '#initialize' do
    context 'when no value is provided' do
      it 'sets default due date to 14 days from now' do
        travel_to Time.zone.local(2025, 1, 15, 12, 0, 0) do
          due_date = described_class.new
          expect(due_date.value).to eq(14.days.from_now)
        end
      end
    end

    context 'when a value is provided' do
      subject(:due_date) { described_class.new(custom_date) }

      let(:custom_date) { 7.days.from_now }

      it 'uses the provided value' do
        expect(due_date.value).to eq(custom_date)
      end
    end
  end

  describe '.from_now' do
    it 'creates a due date 14 days from now' do
      travel_to Time.zone.local(2025, 1, 15, 12, 0, 0) do
        due_date = described_class.from_now
        expect(due_date.value).to eq(14.days.from_now)
      end
    end
  end

  describe '#overdue?' do
    context 'when due date is in the past' do
      subject(:due_date) { described_class.new(1.day.ago) }

      it 'returns true' do
        expect(due_date).to be_overdue
      end
    end

    context 'when due date is in the future' do
      subject(:due_date) { described_class.new(1.day.from_now) }

      it 'returns false' do
        expect(due_date).not_to be_overdue
      end
    end

    context 'when due date is exactly now' do
      it 'returns false' do
        travel_to Time.zone.local(2025, 1, 15, 12, 0, 0) do
          due_date = described_class.new(Time.current)
          expect(due_date).not_to be_overdue
        end
      end
    end
  end

  describe '#due_today?' do
    context 'when due date is today' do
      subject(:due_date) { described_class.new(Time.current) }

      it 'returns true' do
        expect(due_date).to be_due_today
      end
    end

    context 'when due date is tomorrow' do
      subject(:due_date) { described_class.new(1.day.from_now) }

      it 'returns false' do
        expect(due_date).not_to be_due_today
      end
    end

    context 'when due date was yesterday' do
      subject(:due_date) { described_class.new(1.day.ago) }

      it 'returns false' do
        expect(due_date).not_to be_due_today
      end
    end
  end

  describe '#days_remaining' do
    context 'when due date is in the future' do
      subject(:due_date) { described_class.new(5.days.from_now) }

      it 'returns the number of days remaining' do
        expect(due_date.days_remaining).to eq(5)
      end
    end

    context 'when due date is today' do
      subject(:due_date) { described_class.new(Time.current) }

      it 'returns zero' do
        expect(due_date.days_remaining).to eq(0)
      end
    end

    context 'when due date is overdue' do
      subject(:due_date) { described_class.new(3.days.ago) }

      it 'returns zero' do
        expect(due_date.days_remaining).to eq(0)
      end
    end
  end

  describe '#to_datetime' do
    subject(:due_date) { described_class.new(expected_value) }

    let(:expected_value) { 7.days.from_now }

    it 'returns the value' do
      expect(due_date.to_datetime).to eq(expected_value)
    end
  end

  describe '#==' do
    let(:date_value) { 7.days.from_now }

    context 'when comparing with another DueDate with same value' do
      it 'returns true' do
        due_date1 = described_class.new(date_value)
        due_date2 = described_class.new(date_value)
        expect(due_date1).to eq(due_date2)
      end
    end

    context 'when comparing with another DueDate with different value' do
      it 'returns false' do
        due_date1 = described_class.new(7.days.from_now)
        due_date2 = described_class.new(14.days.from_now)
        expect(due_date1).not_to eq(due_date2)
      end
    end

    context 'when comparing with a non-DueDate object' do
      subject(:due_date) { described_class.new(date_value) }

      it 'returns false' do
        expect(due_date).not_to eq(date_value)
      end
    end

    context 'when comparing with nil' do
      subject(:due_date) { described_class.new(date_value) }

      it 'returns false' do
        expect(due_date).not_to be_nil
      end
    end
  end

  describe 'LOAN_PERIOD_DAYS' do
    it 'is set to 14 days' do
      expect(described_class::LOAN_PERIOD_DAYS).to eq(14)
    end
  end
end
