class AvatarsController < ApplicationController
  before_action :authenticate_user!, only: :update

  def show
    svg = AvatarPreset.svg(
      params[:color],
      params[:character]
    )

    return head :not_found unless svg

    expires_in(
      Rails.env.development? ? 0.seconds : 1.day,
      public: true
    )

    send_data svg,
              type: "image/svg+xml",
              disposition: "inline"
  end

  def update
    selection = params.expect(
      user: [:avatar_color, :avatar_character]
    )

    unless AvatarPreset.valid?(
      selection[:avatar_color],
      selection[:avatar_character]
    )
      return render_error("Выберите цвет и персонажа")
    end

    if current_user.update(selection)
      respond_to do |format|
        format.turbo_stream do
          render turbo_stream: [
            turbo_stream.replace(
              "profile_avatar",
              partial: "application/profile_avatar",
              locals: { user: current_user }
            ),

            turbo_stream.replace(
              "profile_avatar_editor",
              partial: "application/avatar_builder",
              locals: {
                user: current_user,
                section: profile_section
              }
            )
          ]
        end

        format.html do
          redirect_to profile_path(section: profile_section),
                      notice: "Аватар обновлён",
                      status: :see_other
        end
      end
    else
      message = current_user.errors.full_messages.to_sentence
      current_user.reload

      render_error(message)
    end
  end

  private

  def profile_section
    params[:section].to_s.presence
  end

  def render_error(message)
    respond_to do |format|
      format.turbo_stream do
        render turbo_stream: turbo_stream.replace(
          "profile_avatar_editor",
          partial: "application/avatar_builder",
          locals: {
            user: current_user,
            section: profile_section,
            error: message,
            auto_open: true
          }
        ), status: :unprocessable_entity
      end

      format.html do
        redirect_to profile_path(section: profile_section),
                    alert: message,
                    status: :see_other
      end
    end
  end
end