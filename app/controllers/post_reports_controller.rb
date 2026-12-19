class PostReportsController < ApplicationController
  include MediaNavigation

  before_action :authenticate_user!

  def create
    @post = Post.published.find(params[:post_id])
    report = @post.post_reports.find_or_initialize_by(user: current_user)

    authorize! :create, report

    if report.persisted?
      redirect_to media_return_path(@post), notice: "Вы уже отправили жалобу на этот пост", status: :see_other
    else
      report.reason = params[:reason].to_s.strip.presence

      if report.save
        redirect_to media_return_path(@post), notice: "Жалоба отправлена", status: :see_other
      else
        redirect_to media_return_path(@post), alert: report.errors.full_messages.to_sentence, status: :see_other
      end
    end
  rescue ActiveRecord::RecordNotUnique
    redirect_to media_return_path(@post), notice: "Вы уже отправили жалобу на этот пост", status: :see_other
  end
end