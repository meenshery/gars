module Admin
  class AccessRequestsController < BaseController
    def index
      authorize! :read, AccessRequest

      @access_requests = AccessRequest.includes(:invite)
        .order(created_at: :desc, id: :desc)

      @registered_emails = User
        .where(email: @access_requests.map(&:email))
        .pluck(:email)
        .to_set
    end
  end
end