require "test_helper"

class MissionControl::Jobs::Progress::StoreTest < ActiveSupport::TestCase
  setup do
    @job_id = SecureRandom.uuid
    @store = MissionControl::Jobs::Progress::Store.current
  end

  test "upsert and find progress" do
    @store.upsert(job_id: @job_id, current: 3, total: 10, percent: 30, message: "Working")

    record = @store.find(@job_id)
    assert_equal @job_id, record.job_id
    assert_equal 3, record.current
    assert_equal 10, record.total
    assert_equal 30, record.percent
    assert_equal "Working", record.message
    assert_not record.stop_requested?
  end

  test "find_multi returns records by job id" do
    other_id = SecureRandom.uuid
    @store.upsert(job_id: @job_id, current: 1, total: 2, percent: 50)
    @store.upsert(job_id: other_id, current: 2, total: 2, percent: 100)

    result = @store.find_multi([ @job_id, other_id, "missing" ])
    assert_equal 2, result.size
    assert_equal 50, result[@job_id].percent
    assert_equal 100, result[other_id].percent
  end

  test "request_stop creates a row when none exists" do
    @store.request_stop(@job_id)

    assert @store.stop_requested?(@job_id)
    assert @store.find(@job_id).stop_requested?
  end

  test "complete deletes the row" do
    @store.upsert(job_id: @job_id, current: 1, total: 2, percent: 50)
    @store.complete(@job_id)

    assert_nil @store.find(@job_id)
  end

  test "falls back to null store when the table is missing" do
    MissionControl::Jobs::Progress::Store.stubs(:available?).returns(false)
    MissionControl::Jobs::Progress::Store.reset!
    store = MissionControl::Jobs::Progress::Store.current

    assert_instance_of MissionControl::Jobs::Progress::NullStore, store
    assert_nil store.upsert(job_id: @job_id, current: 1)
    assert_nil store.find(@job_id)
    assert_equal({}, store.find_multi([ @job_id ]))
    assert_not store.stop_requested?(@job_id)
    assert_nil store.request_stop(@job_id)
    assert_nil store.complete(@job_id)
  ensure
    MissionControl::Jobs::Progress::Store.unstub(:available?)
    MissionControl::Jobs::Progress::Store.reset!
  end
end
