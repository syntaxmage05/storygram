# frozen_string_literal: true

class Api::V1::BaseController < ApplicationController
  before_action :authenticate_user!

  rescue_from ActiveRecord::RecordNotFound, with: :not_found
  rescue_from ActionController::ParameterMissing, with: :parameter_missing
  rescue_from ActiveRecord::RecordInvalid, with: :record_invalid

  private

    def current_user
      @_current_user ||= user
    end

    def not_found
      render json: {
        error: "Record not found",
        status: 404
      }, status: :not_found
    end

    def parameter_missing(exception)
      render json: {
        error: exception.message,
        status: 422
      }, status: :unprocessable_entity
    end

    def record_invalid(exception)
      render json: {
        error: exception.record.errors.full_message,
        status: 422
      }, status: :unprocessable_entity
    end
end
