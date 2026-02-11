require "test_helper"

class AuthFlowTest < ActionDispatch::IntegrationTest
  test "admin can log in and log out" do
    admin = admins(:one)

    post login_path, params: {
      session: {
        role: "admin",
        username: admin.username,
        password: "password123"
      }
    }
    follow_redirect!

    assert_response :success
    assert_match "You are logged in as", response.body
    assert_match admin.username, response.body

    delete logout_path
    follow_redirect!

    assert_response :success
    assert_match "Logged out.", response.body
  end

  test "volunteer can log in" do
    volunteer = volunteers(:one)

    post login_path, params: {
      session: {
        role: "volunteer",
        username: volunteer.username,
        password: "password123"
      }
    }
    follow_redirect!

    assert_response :success
    assert_match "You are logged in as", response.body
    assert_match volunteer.username, response.body
  end

  test "volunteer can register" do
    assert_difference -> { Volunteer.count }, 1 do
      post volunteer_registration_path, params: {
        volunteer: {
          full_name: "New Volunteer",
          username: "new_volunteer",
          email: "new_volunteer@example.com",
          password: "password123",
          password_confirmation: "password123",
          phone: "5551112222",
          address: "3 Main St",
          skills: "Outreach"
        }
      }
    end

    follow_redirect!
    assert_response :success
    assert_match "Volunteer account created", response.body
    assert_equal "new_volunteer", Volunteer.order(:created_at).last.username
  end

  test "volunteer registration rejects invalid data" do
    assert_no_difference -> { Volunteer.count } do
      post volunteer_registration_path, params: {
        volunteer: {
          full_name: "Missing Username",
          username: "",
          email: "invalid_volunteer@example.com",
          password: "password123",
          password_confirmation: "password123"
        }
      }
    end

    assert_response :unprocessable_entity
    assert_match "error", response.body
  end
end
