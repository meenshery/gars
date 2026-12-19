class PostReactionsController < ApplicationController
  include MediaNavigation

  before_action :authenticate_user!
  before_action :set_post

  def create
    value = params[:value].to_s

    unless %w[1 -1].include?(value)
      return redirect_to media_return_path(@post), alert: "Неизвестная реакция", status: :see_other
    end

    reaction = @post.post_reactions.find_or_create_by!(user: current_user) do |record|
      record.value = value.to_i
      authorize! :create, record
    end

    authorize! :update, reaction
    reaction.update!(value: value.to_i)

    redirect_to media_return_path(@post), status: :see_other
  end

  def destroy
    reaction = @post.post_reactions.find_by(user: current_user)

    if reaction
      authorize! :destroy, reaction
      reaction.destroy!
    end

    redirect_to media_return_path(@post), status: :see_other
  end

  private

  def set_post
    @post = Post.published.find(params[:post_id])
  end
end