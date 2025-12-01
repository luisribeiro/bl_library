# frozen_string_literal: true

require 'rails_helper'

RSpec.describe API::V1::TasksController, type: :controller do
  let(:user) { create(:user) }
  let(:other_user) { create(:user) }

  before do
    allow(controller).to receive_messages(authenticate_user!: true, current_user: user)
  end

  describe 'GET #index' do
    it 'returns all tasks for the current user' do
      create_list(:task, 3, user: user)
      create(:task, user: other_user)

      get :index

      expect(response).to have_http_status(:ok)
      json_response = response.parsed_body
      expect(json_response.size).to eq(3)
    end

    it 'returns empty array when user has no tasks' do
      get :index

      expect(response).to have_http_status(:ok)
      json_response = response.parsed_body
      expect(json_response).to eq([])
    end
  end

  describe 'GET #show' do
    let(:task) { create(:task, user: user) }

    it 'returns the task when it belongs to user' do
      get :show, params: { id: task.id }

      expect(response).to have_http_status(:ok)
      json_response = response.parsed_body
      expect(json_response['id']).to eq(task.id)
    end

    it 'returns not found when task does not belong to user' do
      other_task = create(:task, user: other_user)

      get :show, params: { id: other_task.id }

      expect(response).to have_http_status(:not_found)
    end

    it 'returns not found when task does not exist' do
      get :show, params: { id: 99_999 }

      expect(response).to have_http_status(:not_found)
    end
  end

  describe 'POST #create' do
    let(:valid_attributes) do
      {
        task: {
          title: 'New Task',
          description: 'Task description',
          status: 'todo',
          due_date: 1.week.from_now.to_date
        }
      }
    end

    it 'creates a new task' do
      expect do
        post :create, params: valid_attributes
      end.to change(Task, :count).by(1)

      expect(response).to have_http_status(:created)
      json_response = response.parsed_body
      expect(json_response['title']).to eq('New Task')
    end

    it 'creates task with default status when not provided' do
      params = { task: { title: 'Task', description: 'Description', due_date: 1.week.from_now.to_date } }

      post :create, params: params

      expect(response).to have_http_status(:created)
      json_response = response.parsed_body
      expect(json_response['status']).to eq('todo')
    end

    it 'returns unprocessable entity for empty title' do
      invalid_params = { task: { title: '', description: 'Desc', status: 'todo', due_date: 1.week.from_now.to_date } }

      post :create, params: invalid_params

      expect(response).to have_http_status(:unprocessable_content)
    end

    it 'returns unprocessable entity for invalid status' do
      invalid_params = {
        task: { title: 'Task', description: 'Desc', status: 'invalid', due_date: 1.week.from_now.to_date }
      }

      post :create, params: invalid_params

      expect(response).to have_http_status(:unprocessable_content)
    end
  end

  describe 'PUT #update' do
    it 'returns unauthorized when task does not belong to user' do
      other_task = create(:task, user: other_user)

      put :update, params: { id: other_task.id, task: { title: 'Updated' } }

      expect(response).to have_http_status(:unauthorized)
    end

    it 'returns not found when task does not exist' do
      put :update, params: { id: 99_999, task: { title: 'Updated' } }

      expect(response).to have_http_status(:not_found)
    end
  end

  describe 'DELETE #destroy' do
    let!(:task) { create(:task, user: user) }

    it 'deletes the task' do
      expect do
        delete :destroy, params: { id: task.id }
      end.to change(Task, :count).by(-1)

      expect(response).to have_http_status(:no_content)
    end

    it 'returns unauthorized when task does not belong to user' do
      other_task = create(:task, user: other_user)

      expect do
        delete :destroy, params: { id: other_task.id }
      end.not_to change(Task, :count)

      expect(response).to have_http_status(:unauthorized)
    end

    it 'returns not found when task does not exist' do
      delete :destroy, params: { id: 99_999 }

      expect(response).to have_http_status(:not_found)
    end
  end
end
