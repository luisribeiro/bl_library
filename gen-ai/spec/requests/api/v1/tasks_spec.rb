# frozen_string_literal: true

require 'swagger_helper'

RSpec.describe 'api/v1/tasks', type: :request do
  path '/api/v1/tasks' do
    get('list tasks') do
      tags 'Tasks'
      security [{ bearer_auth: [] }]
      produces 'application/json'
      parameter name: :'access-token', in: :header, type: :string, required: true
      parameter name: :client, in: :header, type: :string, required: true
      parameter name: :uid, in: :header, type: :string, required: true

      response(200, 'successful') do
        run_test!
      end

      response(401, 'unauthorized') do
        run_test!
      end
    end

    post('create task') do
      tags 'Tasks'
      security [{ bearer_auth: [] }]
      consumes 'application/json'
      produces 'application/json'
      parameter name: :'access-token', in: :header, type: :string, required: true
      parameter name: :client, in: :header, type: :string, required: true
      parameter name: :uid, in: :header, type: :string, required: true
      parameter name: :task, in: :body, schema: {
        type: :object,
        properties: {
          task: {
            type: :object,
            properties: {
              title: { type: :string, example: 'New Task' },
              description: { type: :string, example: 'Task description' },
              status: { type: :string, example: 'todo', enum: %w[todo doing done] },
              due_date: { type: :string, format: :date, example: '2025-12-31' }
            },
            required: %w[title due_date]
          }
        },
        required: ['task']
      }

      response(201, 'created') do
        run_test!
      end

      response(422, 'unprocessable entity') do
        run_test!
      end

      response(401, 'unauthorized') do
        run_test!
      end
    end
  end

  path '/api/v1/tasks/{id}' do
    parameter name: 'id', in: :path, type: :string, description: 'Task ID'

    get('show task') do
      tags 'Tasks'
      security [{ bearer_auth: [] }]
      produces 'application/json'
      parameter name: :'access-token', in: :header, type: :string, required: true
      parameter name: :client, in: :header, type: :string, required: true
      parameter name: :uid, in: :header, type: :string, required: true

      response(200, 'successful') do
        run_test!
      end

      response(404, 'not found') do
        run_test!
      end

      response(401, 'unauthorized') do
        run_test!
      end
    end

    patch('update task') do
      tags 'Tasks'
      security [{ bearer_auth: [] }]
      consumes 'application/json'
      produces 'application/json'
      parameter name: :'access-token', in: :header, type: :string, required: true
      parameter name: :client, in: :header, type: :string, required: true
      parameter name: :uid, in: :header, type: :string, required: true
      parameter name: :task, in: :body, schema: {
        type: :object,
        properties: {
          task: {
            type: :object,
            properties: {
              title: { type: :string },
              description: { type: :string },
              status: { type: :string, enum: %w[todo doing done] },
              due_date: { type: :string, format: :date }
            }
          }
        },
        required: ['task']
      }

      response(200, 'successful') do
        run_test!
      end

      response(404, 'not found') do
        run_test!
      end

      response(401, 'unauthorized') do
        run_test!
      end
    end

    put('update task') do
      tags 'Tasks'
      security [{ bearer_auth: [] }]
      consumes 'application/json'
      produces 'application/json'
      parameter name: :'access-token', in: :header, type: :string, required: true
      parameter name: :client, in: :header, type: :string, required: true
      parameter name: :uid, in: :header, type: :string, required: true
      parameter name: :task, in: :body, schema: {
        type: :object,
        properties: {
          task: {
            type: :object,
            properties: {
              title: { type: :string },
              description: { type: :string },
              status: { type: :string, enum: %w[todo doing done] },
              due_date: { type: :string, format: :date }
            }
          }
        },
        required: ['task']
      }

      response(200, 'successful') do
        run_test!
      end

      response(401, 'unauthorized') do
        run_test!
      end
    end

    delete('delete task') do
      tags 'Tasks'
      security [{ bearer_auth: [] }]
      parameter name: :'access-token', in: :header, type: :string, required: true
      parameter name: :client, in: :header, type: :string, required: true
      parameter name: :uid, in: :header, type: :string, required: true

      response(204, 'no content') do
        run_test!
      end

      response(404, 'not found') do
        run_test!
      end

      response(401, 'unauthorized') do
        run_test!
      end
    end
  end
end
