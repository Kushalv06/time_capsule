require "test_helper"

class CapsulesControllerTest < ActionDispatch::IntegrationTest
  setup { sign_in_as(users(:one)) }

  test "index renders all capsules and hides locked body" do
    get capsules_url
    assert_response :success
    assert_includes response.body, capsules(:locked_capsule).title
    assert_includes response.body, capsules(:unlocked_capsule).title
    assert_not_includes response.body, capsules(:locked_capsule).body
    assert_includes response.body, capsules(:unlocked_capsule).body
  end

  test "index filters locked capsules" do
    get capsules_url(filter: "locked")
    assert_response :success
    assert_includes response.body, capsules(:locked_capsule).title
    assert_not_includes response.body, capsules(:unlocked_capsule).title
    assert_not_includes response.body, capsules(:unlocks_today_capsule).title
  end

  test "index filters unlocked capsules" do
    get capsules_url(filter: "unlocked")
    assert_response :success
    assert_includes response.body, capsules(:unlocked_capsule).title
    assert_includes response.body, capsules(:unlocks_today_capsule).title
    assert_not_includes response.body, capsules(:locked_capsule).title
  end

  test "show hides locked capsule body" do
    capsule = capsules(:locked_capsule)
    get capsule_url(capsule)
    assert_response :success
    assert_includes response.body, capsule.title
    assert_not_includes response.body, capsule.body
  end

  test "show reveals unlocked capsule body" do
    capsule = capsules(:unlocked_capsule)
    get capsule_url(capsule)
    assert_response :success
    assert_includes response.body, capsule.title
    assert_includes response.body, capsule.body
  end

  test "create saves valid capsule and redirects with notice" do
    unlock_date = Date.today + 30

    assert_difference("Capsule.count", 1) do
      post capsules_url, params: {
        capsule: {
          title: "Next month note",
          body: "Hello future me",
          unlock_on: unlock_date
        }
      }
    end

    assert_response :redirect
    assert_redirected_to capsule_url(Capsule.last)
    assert_equal "Capsule sealed until #{unlock_date}.", flash[:notice]
  end

  test "create rejects invalid capsule with unprocessable entity" do
    assert_no_difference("Capsule.count") do
      post capsules_url, params: {
        capsule: { title: "", body: "", unlock_on: nil }
      }
    end

    assert_response :unprocessable_entity
  end

  test "destroy deletes capsule and redirects with see_other" do
    capsule = capsules(:locked_capsule)

    assert_difference("Capsule.count", -1) do
      delete capsule_url(capsule)
    end

    assert_response :see_other
    assert_redirected_to capsules_url
    assert_equal "Capsule deleted.", flash[:notice]
  end

  test "edit route returns not found" do
    capsule = capsules(:unlocked_capsule)
    get "/capsules/#{capsule.id}/edit"
    assert_response :not_found
  end
end
