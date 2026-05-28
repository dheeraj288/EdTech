# frozen_string_literal: true

module BxBlockComments
  class CommentsController < ApplicationController
    before_action :current_user
    before_action :load_comment, only: %i[like dislike show]
    
    def index
      condition = get_search_condition
      comments = Comment.where(condition)
      if comments.present?
        result = CommentSerializer.new(
          comments.first).serializable_hash
        render json: result, status: :ok
      else
        render json: {
          errors: [
            {message: "No comments."}
          ]
        }, status: :ok
      end
    end

    def get_search_condition
      condition = "account_id = #{current_user.id}"
      condition += " and commentable_id = #{params[:commentable_id]}" if params[:commentable_id].present?
      condition += " and commentable_type = '#{params[:commentable_type]}'" if params[:commentable_type].present?
      condition
    end

    def search
      @comments = Comment.where("comment ILIKE :search", search: "%#{search_params[:query]}%")
      render json: CommentSerializer.new(
        @comments, meta: {success: true, message: "Comment details."}
      ).serializable_hash, status: :ok
    end

    def show
      render json: CommentSerializer.new(
        @comment,
        meta: {success: true, message: "Comment details."},
        params: {current_user: current_user}
      ).serializable_hash, status: :ok
    end

    def create
      @comment = BxBlockComments::Comment.new(comment_params)
      @comment.account_id = current_user.id
      if @comment.save
        render json: CommentSerializer.new(
          @comment,
          meta: {
            success: true, message: "Comment created."
          },
          params: {current_user: current_user}
        ).serializable_hash, status: :created
      else
        render json: {errors: format_activerecord_errors(@comment.errors)},
          status: :unprocessable_entity
      end
    end

    def update
      @comment = Comment.find_by(id: params[:id], account_id: current_user.id)

      unless @comment.present?
        return render json: {
          errors: [
            {message: "Comment does not exist."}
          ]
        }, status: :unprocessable_entity
      end

      if @comment.update(comment: comment_params["comment"])
        render json: CommentSerializer.new(
          @comment,
          meta: {
            success: true, message: "Comment updated."
          },
          params: {current_user: current_user}
        ).serializable_hash, status: :ok
      else
        render json: {errors: format_activerecord_errors(@comment.errors)},
          status: :unprocessable_entity
      end
    end

    def destroy
      @comment = Comment.find_by(id: params[:id], account_id: current_user.id)

      unless @comment.present?
        return render json: {
          errors: [
            {message: "Comment does not exist."}
          ]
        }, status: :unprocessable_entity
      end

      if @comment.destroy
        render json: {message: "Comment deleted."}, status: :ok
      else
        render json: {errors: format_activerecord_errors(@comment.errors)},
          status: :unprocessable_entity
      end
    end

    private

    def comment_params
      params.require(:comment).permit(:commentable_id, :commentable_type, :comment)
    end

    def format_activerecord_errors(errors)
      result = []
      errors.each do |attribute, error|
        result << {attribute => error}
      end
      result
    end

    def search_params
      params.permit(:query)
    end

    def load_comment
      @comment = BxBlockComments::Comment.find_by(id: params[:id])
      if @comment.nil?
        render json: {message: "Does not exist"},
          status: :not_found
      end
    end
  end
end
