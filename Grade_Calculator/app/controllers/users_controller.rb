class UsersController < ApplicationController
  # Students can only see and change their own account
  before_action :require_login, :set_user, only: [:show, :edit, :update, :destroy]

  def show
  end

  def new
    @user = User.new
  end

  def edit
  end

  def create
    @user = User.new(user_params)

    respond_to do |format|
      if @user.save
        format.html { redirect_to new_session_path }
        format.json { render :show, status: :created, location: @user }
      else
        format.html { render :new, status: :unprocessable_content }
        format.json { render json: @user.errors, status: :unprocessable_content }
      end
    end
  end

  def update
    respond_to do |format|
      if @user.update(user_params)
        format.html { redirect_to @user, notice: 'User was successfully updated.' }
        format.json { render :show, status: :ok, location: @user }
      else
        format.html { render :edit, status: :unprocessable_content }
        format.json { render json: @user.errors, status: :unprocessable_content }
      end
    end
  end

  def destroy
    @user.destroy
    logout
    respond_to do |format|
      format.html { redirect_to root_url, status: :see_other }
      format.json { head :no_content }
    end
  end

  private
    def set_user
      @user = current_user
      head :not_found unless @user.id.to_s == params[:id]
    end

    def user_params
      params.require(:user).permit(:email, :password, :password_confirmation, :studentName, :schoolName)
    end
end
