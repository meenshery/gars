module Admin
  class PostReportsController < BaseController
    def index
      authorize! :read, PostReport

      reports = PostReport.where(resolved_at: nil)
        .includes(
          :user,
          post: {
            cover_attachment: :blob,
            images_attachments: :blob,
            user: { avatar_image_attachment: :blob }
          }
        )
        .order(created_at: :desc, id: :desc)

      query = params[:query].to_s.strip.downcase

      if query.present?
        reports = reports.select do |report|
          author = report.post.user

          author.username.to_s.downcase.include?(query) ||
            author.email.to_s.downcase.include?(query)
        end
      end

      @reported_posts = reports.group_by(&:post)
    end

    def update
      report = PostReport.find(params[:id])
      authorize! :update, report

      report.update!(resolved_at: Time.current) unless report.resolved_at?

      redirect_to admin_post_reports_path(query: params[:query].presence),
        notice: "Жалоба рассмотрена",
        status: :see_other
    end
  end
end