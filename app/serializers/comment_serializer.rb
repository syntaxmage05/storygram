# frozen_string_literal: true

class CommentSerializer
  include JSONAPI::Serializer
  attributes :id, :body, :editable, :created_at

  belongs_to :user, :post
end
