module Admin
  class UsersController < BaseController
    def index
      authorize! :read, User

      @users = User.with_attached_avatar_image
        .order(created_at: :desc, id: :desc)

      query = params[:query].to_s.strip.downcase

      if query.present?
        ids = @users.pluck(:id, :username, :email).filter_map do |id, username, email|
          id if username.to_s.downcase.include?(query) ||
                email.to_s.downcase.include?(query)
        end

        @users = @users.where(id: ids)
      end
    end

    def destroy
      user = User.find(params[:id])
      authorize! :destroy, user

      user.with_lock do
        authorize! :destroy, user
        user.destroy!
      end

      redirect_to admin_users_path(query: params[:query].presence),
        notice: "Пользователь удалён",
        status: :see_other

    rescue ActiveRecord::RecordNotDestroyed, ActiveRecord::InvalidForeignKey
      redirect_to admin_users_path(query: params[:query].presence),
        alert: "Не удалось удалить пользователя",
        status: :see_other
    end
  end
end