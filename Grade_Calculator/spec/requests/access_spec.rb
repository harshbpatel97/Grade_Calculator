require 'rails_helper'

describe "Access to accounts", type: :request do
  def create_user(email)
    User.create!(studentName: "Student", email: email, password: "1234", password_confirmation: "1234", schoolName: "UNCC")
  end

  def log_in(user)
    post sessions_path, params: { email: user.email, password: "1234" }
  end

  let!(:owner) { create_user("owner@email.com") }
  let!(:other) { create_user("other@email.com") }

  it "does not list users" do
    log_in(owner)
    ["/users", "/users.json"].each do |path|
      begin
        get path
      rescue ActionController::RoutingError
        next
      end
      expect(response.body).not_to include("other@email.com")
    end
  end

  context "when logged out" do
    it "does not show, change or delete an account" do
      get user_path(owner, format: :json)
      expect(response.body).not_to include("owner@email.com")
      patch user_path(owner), params: { user: { password: "hacked", password_confirmation: "hacked" } }
      expect(owner.reload.authenticate("1234")).to be_truthy
      delete user_path(owner)
      expect(User.exists?(owner.id)).to be(true)
    end

    it "sends the calculator pages to the login page" do
      [calculator_gradeCalculator_path, calculator_gradeTable_path].each do |path|
        get path
        expect(response).to redirect_to(new_session_path)
      end
      post grades_path, params: { grade: { assignment1: "Test" } }
      expect(response).to redirect_to(new_session_path)
    end
  end

  context "when logged in as someone else" do
    before { log_in(other) }

    it "does not show, change or delete the account" do
      get user_path(owner, format: :json)
      expect(response.body).not_to include("owner@email.com")
      patch user_path(owner), params: { user: { password: "hacked", password_confirmation: "hacked" } }
      expect(owner.reload.authenticate("1234")).to be_truthy
      delete user_path(owner)
      expect(User.exists?(owner.id)).to be(true)
    end
  end

  it "lets a student change and delete their own account, including saved grades" do
    log_in(owner)
    post grades_path, params: { grade: { assignment1: "Test" } }
    patch user_path(owner), params: { user: { schoolName: "NCSU" } }
    expect(owner.reload.schoolName).to eq("NCSU")
    delete user_path(owner)
    expect(User.exists?(owner.id)).to be(false)
    expect(Grade.count).to eq(0)
    get calculator_gradeCalculator_path
    expect(response).to redirect_to(new_session_path)
  end

  it "rejects a wrong password" do
    post sessions_path, params: { email: owner.email, password: "wrong" }
    expect(response).to have_http_status(:unprocessable_content)
    expect(response.body).to include("incorrect email/password")
  end

  it "does not log out through a plain link" do
    log_in(owner)
    begin
      get "/sessions/destroy"
    rescue ActionController::RoutingError
      nil
    end
    get calculator_gradeCalculator_path
    expect(response).to have_http_status(:ok)
  end
end
