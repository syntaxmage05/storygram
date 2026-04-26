# frozen_string_literal: true

class Api::V1::UsersController < BaseController
  def show
    render json: {
      status: {
        code: 200,
        message: "User found"
      },
      data: UserSerializer.new(current_user).serializable_hash[:data][:attributes]
    }, status: :ok
  end
end
