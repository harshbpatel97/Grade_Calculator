class ApplicationController < ActionController::Base
    include SessionsHelper
    add_flash_types :danger, :info, :warning, :success, :alert

    private

    def require_login
        redirect_to new_session_path unless sign_in?
    end
end
