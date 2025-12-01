# frozen_string_literal: true

require 'swagger_helper'

RSpec.describe 'api/v1/auth', type: :request do
  path '/api/v1/auth' do
    post('sign up') do
      tags 'Authentication'
      consumes 'application/json'
      produces 'application/json'
      parameter name: :user, in: :body, schema: {
        type: :object,
        properties: {
          email: { type: :string, example: 'user@example.com' },
          password: { type: :string, example: 'password123' },
          password_confirmation: { type: :string, example: 'password123' },
          name: { type: :string, example: 'John Doe' }
        },
        required: %w[email password password_confirmation name]
      }

      response(200, 'successful') do
        run_test!
      end

      response(422, 'unprocessable entity') do
        run_test!
      end
    end
  end

  path '/api/v1/auth/sign_in' do
    post('sign in') do
      tags 'Authentication'
      consumes 'application/json'
      produces 'application/json'
      parameter name: :credentials, in: :body, schema: {
        type: :object,
        properties: {
          email: { type: :string, example: 'user@example.com' },
          password: { type: :string, example: 'password123' }
        },
        required: %w[email password]
      }

      response(200, 'successful') do
        run_test!
      end

      response(401, 'unauthorized') do
        run_test!
      end
    end
  end

  path '/api/v1/auth/sign_out' do
    delete('sign out') do
      tags 'Authentication'
      security [{ bearer_auth: [] }]
      parameter name: :'access-token', in: :header, type: :string, required: true
      parameter name: :client, in: :header, type: :string, required: true
      parameter name: :uid, in: :header, type: :string, required: true

      response(200, 'successful') do
        run_test!
      end

      response(404, 'not found - invalid credentials') do
        run_test!
      end
    end
  end
end
