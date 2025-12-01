class BorrowingSerializer
  include JSONAPI::Serializer

  attributes :id, :book_id, :borrowed_at, :due_date, :returned_at

  attribute :active, &:active?

  attribute :overdue, &:overdue?

  attribute :book_title do |object|
    object.respond_to?(:book_title) ? object.book_title : nil
  end

  attribute :book_author do |object|
    object.respond_to?(:book_author) ? object.book_author : nil
  end

  attribute :user do |object|
    object.respond_to?(:user) ? object.user : nil
  end
end
