module Admin
  class PostReportsController < BaseController
    def index
      authorize! :read, PostReport

      @reports = PostReport
        .includes(:user, post: :user)
        .order(
          Arel.sql("CASE WHEN resolved_at IS NULL THEN 0 ELSE 1 END"),
          created_at: :desc
        )
    end

    def update
      report = PostReport.find(params[:id])

      authorize! :update, report

      report.update!(resolved_at: Time.current)

      redirect_to admin_post_reports_path,
                  notice: "Жалоба рассмотрена",
                  status: :see_other
    end
  end
end