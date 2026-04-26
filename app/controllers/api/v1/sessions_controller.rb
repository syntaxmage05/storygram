# frozen_string_literal: true

class Api::V1::SessionsController < Devise::SessionsController
  respond_to :json
  skip_before_action :verify_signed_out_user, only: :destroy

  def create
    user = User.find_by(email: sign_in_params[:email])

    if user&.valid_password?(sign_in_params[:password])
      sign_in(user, store: false)
      token = request.env["warden-jwt_auth.token"]

      render json: {
        status: { code: 200, message: "Signed in successfully" },
        data: UserSerializer.new(user).serializable_hash[:data][:attributes],
        token: token
      }, status: :ok
    else
      render json: {
        status: { code: 401, message: "Invalid email or password" }
      }, status: :unauthorized
    end
  end

  def destroy
    token = request.headers["Authorization"]&.split(" ")&.last

    if token.blank?
      render json: { error: "No token provided" }, status: :bad_request
      return
    end

    begin
      # Decode the token
      payload = Warden::JWTAuth::TokenDecoder.new.call(token)

      # Find the user
      user = User.find_by(id: payload["sub"])

      if user
        # Check if token is already revoked
        if user.jti != payload["jti"]
          render json: {
            status: { code: 401, message: "Token has already been revoked" }
          }, status: :unauthorized
          return
        end

        # Revoke by changing JTI (this invalidates ALL tokens for this user)
        user.update!(jti: SecureRandom.uuid)

        render json: {
          status: { code: 200, message: "Signed out successfully" }
        }, status: :ok
      else
        render json: {
          status: { code: 401, message: "User not found" }
        }, status: :unauthorized
      end
    rescue JWT::DecodeError => e
      render json: {
        status: { code: 400, message: "Invalid token: #{e.message}" }
      }, status: :bad_request
    rescue StandardError => e
      render json: {
        status: { code: 500, message: "Error: #{e.message}" }
      }, status: :internal_server_error
    end
  end

  private

    def sign_in_params
      params.expect(user: [:email, :password])
    end
end
