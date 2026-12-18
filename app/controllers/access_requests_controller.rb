class AccessRequestsController < ApplicationController
  def create
    @access_request = AccessRequest.new(access_request_params)

    if @access_request.save
      session[:access_request_submitted] = true

      respond_to do |format|
        format.turbo_stream

        format.html do
          redirect_to root_path,
                      notice: "Заявка отправлена",
                      status: :see_other
        end
      end
    else
      respond_to do |format|
        format.turbo_stream do
          render :error, status: :unprocessable_entity
        end

        format.html do
          render "welcome/index", status: :unprocessable_entity
        end
      end
    end
  end

  private

  def access_request_params
    params.expect(
      access_request: [
        :email,
        :personal_data_consent,
        :notifications_consent
      ]
    )
  end
end