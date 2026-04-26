# frozen_string_literal: true

class UserSerializer
  include JSONAPI::Serializer
  attributes :id, :email, :first_name, :last_name, :username, :bio, :created_at
end
