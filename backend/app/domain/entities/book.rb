module Domain
  module Entities
    class Book
      attr_reader :id, :title, :author, :genre, :isbn, :total_copies
      attr_accessor :available_copies

      def initialize(attributes = {})
        @id = attributes[:id]
        @title = attributes[:title]
        @author = attributes[:author]
        @genre = attributes[:genre]
        @isbn = ValueObjects::Isbn.new(attributes[:isbn])
        @total_copies = attributes[:total_copies] || 1
        @available_copies = attributes[:available_copies] || @total_copies
      end

      def available?
        available_copies.positive?
      end

      def borrow!
        raise Errors::BookNotAvailableError unless available?

        @available_copies -= 1
      end

      def return!
        @available_copies += 1 if @available_copies < @total_copies
      end
    end
  end
end
