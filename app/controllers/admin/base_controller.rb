module Admin
  class BaseController < ApplicationController
    layout "admin"
    before_action :require_admin

    helper_method :current_admin

    private

    def current_admin
      @current_admin ||= AdminUser.find_by(id: session[:admin_user_id])
    end

    def require_admin
      unless current_admin
        redirect_to sign_in_path, alert: "Please sign in."
      end
    end
  end
end
