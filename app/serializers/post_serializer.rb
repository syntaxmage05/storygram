# frozen_string_literal: true

class PostSerializer
  include JSONAPI::Serializer
  attributes :id, :body, :editable, :created_at

  belongs_to :user
end
