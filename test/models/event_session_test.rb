require "test_helper"

class EventSessionTest < ActiveSupport::TestCase
  test "closing date must be before the start" do
    event_session = event_sessions(:job_fair_tokyo)
    event_session.closing_date = event_session.start_at

    assert_not event_session.valid?
    assert_includes event_session.errors[:closing_date], "は開催日時より前に設定してください"
  end
end
