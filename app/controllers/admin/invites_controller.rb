module Admin
  class InvitesController < BaseController
    def create
      authorize! :create, Invite

      access_request = AccessRequest.find(params.expect(:access_request_id))
      invite = access_request.invite

      if User.exists?(email: access_request.email) ||
         (invite && (invite.token.blank? || invite.invitee_id.present?))
        redirect_to admin_access_requests_path,
                    alert: "Эта заявка уже закрыта",
                    status: :see_other
        return
      end

      invite ||= current_user.invites.create!(
        access_request: access_request,
        token: SecureRandom.hex(32)
      )

      InviteMailer.with(
        email: invite.email,
        token: invite.token
      ).send_link.deliver_now

      redirect_to admin_access_requests_path,
                  notice: "Приглашение отправлено",
                  status: :see_other
    end
  end
end