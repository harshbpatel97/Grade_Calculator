module SessionsHelper
    def login(user)
        # A fresh session stops a session id obtained before login from being reused
        reset_session
        session[:user_id] = user.id
    end

    def current_user
        @current_user ||= User.find_by(id: session[:user_id]) if session[:user_id]
    end

    def sign_in?
        !current_user.nil?
    end

    def logout
        reset_session
        @current_user = nil
    end
end
