class ProfilesController < ApplicationController
  before_action :authenticate_user!

  def show
    @scheduled_posts = current_user.posts.scheduled.order(:published_at, :id)
  end

  def update
    avatar = params.expect(user: [:avatar_image])[:avatar_image]

    if avatar.blank?
      redirect_to profile_path, alert: "Выберите изображение", status: :see_other
    elsif current_user.update(avatar_image: avatar)
      redirect_to profile_path, notice: "Аватар обновлён", status: :see_other
    else
      redirect_to profile_path, alert: current_user.errors.full_messages.to_sentence, status: :see_other
    end
  end
end