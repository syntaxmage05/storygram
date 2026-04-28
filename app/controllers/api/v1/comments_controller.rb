# frozen_string_literal: true

class Api::V1::CommentsController < ApplicationController
  before_action :set_comment, only: [:show, :update, :destroy]
  before_action :authenticate_request

  def index
    @comments = Comment.all

    render json: CommentSerializer.new(@comments).serializable_hash
  end

  def show
    render json: CommentSerializer.new(@comment).serializable_hash
  end

  def create
    @comment = current_user.posts.comments.new(comments_params)

    if @comment.save
      render json: CommentSerializer.new(@comment).serializable_hash
    else
      render json: { errors: @comment.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def update
    if @comment.update(comments_params)
      render json: CommentSerializer.new(@comment).serializable_hash
    else
      render json: { errors: @comment.errors.full_messages }, status: :unprocessable_entity
    end
  end

  def destroy
    @comment.destroy
    head :no_content
  end

  private

    def set_comment
      @comment = current_user.posts.comment.find(params[:id])
    end

    def comments_params
      params.expect(comment: [:body, :editable])
    end
end
