require 'rails_helper'

RSpec.configure do |config|
  config.openapi_root = Rails.root.join('swagger').to_s

  config.openapi_specs = {
    'v1/swagger.yaml' => {
      openapi: '3.0.1',
      info: {
        title: 'Library Management API',
        version: 'v1',
        description: 'API for managing library books, borrowings, and users'
      },
      paths: {},
      servers: [
        {
          url: 'http://localhost:3000',
          description: 'Development server'
        }
      ],
      components: {
        securitySchemes: {
          bearer_auth: {
            type: :http,
            scheme: :bearer,
            bearerFormat: 'JWT'
          }
        },
        schemas: {
          book: {
            type: :object,
            properties: {
              id: { type: :integer },
              title: { type: :string },
              author: { type: :string },
              genre: { type: :string },
              isbn: { type: :string },
              total_copies: { type: :integer },
              available_copies: { type: :integer }
            },
            required: %w[title author genre isbn total_copies]
          },
          user: {
            type: :object,
            properties: {
              id: { type: :integer },
              email: { type: :string },
              name: { type: :string },
              role: { type: :string }
            }
          },
          borrowing: {
            type: :object,
            properties: {
              id: { type: :integer },
              book_id: { type: :integer },
              user_id: { type: :integer },
              borrowed_at: { type: :string, format: 'date-time' },
              due_date: { type: :string, format: 'date-time' },
              returned_at: { type: :string, format: 'date-time', nullable: true }
            }
          },
          error: {
            type: :object,
            properties: {
              error: { type: :string },
              code: { type: :string }
            }
          }
        }
      }
    }
  }

  config.openapi_format = :yaml
end
