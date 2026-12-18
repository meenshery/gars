module Admin
  class AccessRequestsController < BaseController
    def index
      authorize! :read, AccessRequest

      @access_requests = AccessRequest.includes(:invite)
        .order(created_at: :desc, id: :desc)
    end
  end
end