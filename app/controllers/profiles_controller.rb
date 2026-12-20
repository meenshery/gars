class ProfilesController < ApplicationController
  include ProfileContent

  before_action :authenticate_user!

  USERNAME_UNDO_TTL = 10.seconds

  def show
    load_profile_content
  end

  def update
    case params[:profile_action]
    when "rename"
      rename_username
    when "undo_username"
      undo_username
    else
      update_avatar
    end
  end

  private

  def rename_username
    username = params.expect(user: [:username])[:username].to_s.strip

    previous_username = nil

    updated = current_user.with_lock do
      previous_username = current_user.username
      current_user.update(username: username)
    end

    unless updated
      return profile_redirect(
        current_user.errors.full_messages.to_sentence,
        error: true
      )
    end

    if previous_username == current_user.username
      return profile_redirect("Ник не изменился")
    end

    token = SecureRandom.hex(16)

    session[:profile_username_undo] = {
      "user_id" => current_user.id,
      "old_username" => previous_username,
      "new_username" => current_user.username,
      "token" => token,
      "expires_at" => USERNAME_UNDO_TTL.from_now.to_i
    }

    profile_redirect(
      "Ник изменён",
      undo_token: token
    )
  rescue ActiveRecord::RecordNotUnique
    profile_redirect("Этот ник уже занят", error: true)
  end

  def undo_username
    state = session[:profile_username_undo]

    valid = state.is_a?(Hash) &&
      state["user_id"] == current_user.id &&
      state["expires_at"].to_i >= Time.current.to_i &&
      state["token"].present? &&
      state["token"] == params[:undo_token].to_s

    unless valid
      return profile_redirect(
        "Время для отмены изменения истекло",
        error: true
      )
    end

    result = current_user.with_lock do
      if current_user.username != state["new_username"]
        :stale
      elsif current_user.update(username: state["old_username"])
        :restored
      else
        :invalid
      end
    end

    session.delete(:profile_username_undo)

    case result
    when :restored
      profile_redirect("Прежний ник восстановлен")
    when :stale
      profile_redirect(
        "Ник уже был изменён повторно",
        error: true
      )
    else
      profile_redirect(
        current_user.errors.full_messages.to_sentence,
        error: true
      )
    end
  rescue ActiveRecord::RecordNotUnique
    session.delete(:profile_username_undo)

    profile_redirect(
      "Прежний ник уже занят",
      error: true
    )
  end

  def update_avatar
    avatar = params.expect(user: [:avatar_image])[:avatar_image]

    if avatar.blank?
      profile_redirect("Выберите изображение", error: true)
    elsif current_user.update(avatar_image: avatar)
      profile_redirect("Аватар обновлён")
    else
      profile_redirect(
        current_user.errors.full_messages.to_sentence,
        error: true
      )
    end
  end
end