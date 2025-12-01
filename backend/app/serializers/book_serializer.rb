class BookSerializer
  include JSONAPI::Serializer

  attributes :id, :title, :author, :genre, :total_copies, :available_copies

  attribute :isbn do |object|
    object.isbn.to_s
  end

  attribute :available, &:available?
end
