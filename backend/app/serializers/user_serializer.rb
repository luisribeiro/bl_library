class UserSerializer
  include JSONAPI::Serializer

  attributes :id, :email, :name

  attribute :role do |user|
    user.role.to_s
  end
end
