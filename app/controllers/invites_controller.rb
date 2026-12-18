class InvitesController < ApplicationController
  before_action :set_invite

  def use
    authorize! :use, @invite

    @user = User.new(email: @invite.email)
  end

  def create_user
    authorize! :create_user, @invite

    @user = User.new(user_params.merge(email: @invite.email))
    unless params[:personal_data_consent] == "1"
      @user.errors.add(:base, "Подтвердите согласие на обработку персональных данных")
      return render :use, status: :unprocessable_entity
    end

    @invite.with_lock do
      if @invite.token != params[:token] || @invite.invitee_id.present?
        redirect_to root_path, alert: "Приглашение уже использовано"
      elsif @user.save
        @user.create_profile!
        @user.saved_collection

        @invite.update!(
          token: nil,
          invitee: @user
        )

        redirect_to new_user_session_path,
                    notice: "Аккаунт создан",
                    status: :see_other
      else
        render :use, status: :unprocessable_entity
      end
    end
  end

  private

  def set_invite
    token = params[:token]

    if token.is_a?(String) && token.present?
      @invite = Invite.find_by(token: token, invitee_id: nil)
    end

    unless @invite
      redirect_to root_path, alert: "Приглашение недействительно"
    end
  end

  def user_params
    params.expect(user: [:username, :password])
  end
end