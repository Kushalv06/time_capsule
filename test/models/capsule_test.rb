require "test_helper"

class CapsuleTest < ActiveSupport::TestCase
  test "is valid with title, body, and unlock_on" do
    capsule = capsules(:locked_capsule)
    assert capsule.valid?
  end

  test "is invalid without a title" do
    capsule = Capsule.new(body: "Secret", unlock_on: Date.today + 1)
    assert_not capsule.valid?
    assert_includes capsule.errors[:title], "can't be blank"
  end

  test "is invalid without a body" do
    capsule = Capsule.new(title: "Note", unlock_on: Date.today + 1)
    assert_not capsule.valid?
    assert_includes capsule.errors[:body], "can't be blank"
  end

  test "is invalid without an unlock_on date" do
    capsule = Capsule.new(title: "Note", body: "Secret")
    assert_not capsule.valid?
    assert_includes capsule.errors[:unlock_on], "can't be blank"
  end

  test "future capsule is locked and not unlocked" do
    capsule = capsules(:locked_capsule)
    assert capsule.locked?
    assert_not capsule.unlocked?
  end

  test "past capsule is unlocked and not locked" do
    capsule = capsules(:unlocked_capsule)
    assert capsule.unlocked?
    assert_not capsule.locked?
  end

  test "capsule unlocking today is unlocked" do
    capsule = capsules(:unlocks_today_capsule)
    assert capsule.unlocked?
    assert_not capsule.locked?
  end

  test "capsule with nil unlock_on is neither locked nor unlocked" do
    capsule = Capsule.new(title: "Note", body: "Secret", unlock_on: nil)
    assert_not capsule.locked?
    assert_not capsule.unlocked?
  end

  test "locked scope returns only future capsules" do
    locked = Capsule.locked
    assert_includes locked, capsules(:locked_capsule)
    assert_not_includes locked, capsules(:unlocked_capsule)
    assert_not_includes locked, capsules(:unlocks_today_capsule)
  end

  test "unlocked scope returns past and today capsules" do
    unlocked = Capsule.unlocked
    assert_includes unlocked, capsules(:unlocked_capsule)
    assert_includes unlocked, capsules(:unlocks_today_capsule)
    assert_not_includes unlocked, capsules(:locked_capsule)
  end

  test "days_until_unlock returns days remaining for locked capsule" do
    assert_equal 10, capsules(:locked_capsule).days_until_unlock
  end

  test "days_until_unlock returns 0 when unlocked or missing date" do
    assert_equal 0, capsules(:unlocked_capsule).days_until_unlock
    assert_equal 0, capsules(:unlocks_today_capsule).days_until_unlock
    assert_equal 0, Capsule.new.days_until_unlock
  end
end
