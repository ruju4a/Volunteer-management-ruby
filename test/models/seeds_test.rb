require "test_helper"

class SeedsTest < ActiveSupport::TestCase
  test "admin seed is idempotent" do
    Admin.where(username: "admin").delete_all

    load Rails.root.join("db/seeds.rb")
    assert_equal 1, Admin.where(username: "admin").count

    load Rails.root.join("db/seeds.rb")
    assert_equal 1, Admin.where(username: "admin").count
  end
end
