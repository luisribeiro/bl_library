# frozen_string_literal: true

module Domain
  module Entities
    class Task
      attr_reader :id, :title, :description, :status, :due_date, :user_id

      def initialize(id:, title:, description:, status:, due_date:, user_id:)
        @id = id
        @title = title
        @description = description
        @status = Domain::ValueObjects::TaskStatus.new(status)
        @due_date = due_date
        @user_id = user_id
      end

      def valid?
        title.present? && status && due_date && user_id.present?
      end

      def belongs_to_user?(user_id)
        self.user_id == user_id
      end
    end
  end
end
