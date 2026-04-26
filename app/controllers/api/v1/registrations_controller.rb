# frozen_string_literal: true

class Api::V1::RegistrationsController < Devise::RegistrationsController
  respond_to :json

  def create
    user = User.new(sign_up_params)

    if user.save
      sign_in(user, store: false)
      token = request.env["warden-jwt_auth.token"]

      render json: {
        status: {
          code: 201,
          message: "Account created successfully"
        },
        data: UserSerializer.new(user).serializable_hash[:data][:attributes],
        token: token
      }, status: :created
    else
      render json: {
        status: {
          code: 422,
          message: user.errors.full_messages
        }
      }, status: :unprocessable_entity
    end
  end

  def update
    if current_user.update(account_update_params)
      render json: {
        status: {
          code: 200,
          message: "Profile updated successfully"
        },
        data: UserSerializer.new(current_user).serializable_hash[:data][:attributes]
      }, status: :ok
    else
      render json: {
        status: {
          code: 422,
          message: current_user.errors.full_messages
        }
      }, status: :unprocessable_entity
    end
  end

  def destroy
    if current_user.destroy
      sign_out(current_user)
      render json: {
        status: {
          code: 200,
          message: "Account deleted successfully"
        }
      }, status: :ok
    else
      render json: {
        status: {
          code: 422,
          message: "Unable to delete account"
        }
      }, status: :unprocessable_entity
    end
  end

  private

    def sign_up_params
      params.expect(user: [:email, :password, :first_name, :last_name, :username, :bio])
    end

    def account_update_params
      params.expect(user: [:email, :first_name, :last_name, :username, :bio, :current_password])
    end
end
