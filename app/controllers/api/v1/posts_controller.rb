# frozen_string_literal: true

class Api::V1::PostsController < ApplicationController
  before_action :authenticate_request
  before_action :set_post, only: [:show, :update, :destroy]

  # GET /api/v1/posts
  def index
    @posts = Post.all
    render json: { data: @posts }
  end

  # GET /api/v1/posts/:id
  def show
    render json: { data: @post }
  end

  # POST /api/v1/posts
  def create
    @post = current_user.posts.build(post_params)

    if @post.save
      render json: { data: @post }, status: :created
    else
      render json: { errors: @post.errors.full_messages }, status: :unprocessable_entity
    end
  end

  # PATCH/PUT /api/v1/posts/:id
  def update
    if @post.user_id == current_user.id
      if @post.update(post_params)
        render json: { data: @post }
      else
        render json: { errors: @post.errors.full_messages }, status: :unprocessable_entity
      end
    else
      render json: { error: "Not authorized" }, status: :forbidden
    end
  end

  # DELETE /api/v1/posts/:id
  def destroy
    if @post.user_id == current_user.id
      @post.destroy
      render json: { message: "Post deleted successfully" }, status: :ok
    else
      render json: { error: "Not authorized" }, status: :forbidden
    end
  end

  private

    def authenticate_request
      header = request.headers["Authorization"]
      token = header&.split(" ")&.last

      if token
        begin
          payload = Warden::JWTAuth::TokenDecoder.new.call(token)
          @current_user = User.find(payload["sub"])
        rescue JWT::DecodeError => e
          render json: { error: "Invalid token: #{e.message}" }, status: :unauthorized
        rescue ActiveRecord::RecordNotFound
          render json: { error: "User not found" }, status: :unauthorized
        end
      else
        render json: { error: "Authorization token required" }, status: :unauthorized
      end
    end

    def current_user
      @current_user
    end

    def set_post
      @post = Post.find(params[:id])
    end

    def post_params
      params.require(:post).permit(:body, :editable)
    end
end
