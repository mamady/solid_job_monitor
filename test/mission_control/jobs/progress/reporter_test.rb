require "test_helper"

class MissionControl::Jobs::Progress::ReporterTest < ActiveSupport::TestCase
  setup do
    @job = DummyJob.new
    @reporter = @job.progress
  end

  test "register creates a 0% row" do
    @reporter.register(total: 8, message: "Importing")

    record = MissionControl::Jobs::Progress.find(@job.job_id)
    assert_equal 0, record.current
    assert_equal 8, record.total
    assert_equal 0, record.percent
    assert_equal "Importing", record.message
  end

  test "update computes percent from current and total" do
    @reporter.register(total: 10)
    @reporter.update(current: 4)

    assert_equal 40, MissionControl::Jobs::Progress.find(@job.job_id).percent
  end

  test "update accepts an explicit percent" do
    @reporter.update(percent: 45)

    assert_equal 45, MissionControl::Jobs::Progress.find(@job.job_id).percent
  end

  test "increment advances current and percent" do
    @reporter.register(total: 4)
    @reporter.increment
    @reporter.increment(by: 2)

    record = MissionControl::Jobs::Progress.find(@job.job_id)
    assert_equal 3, record.current
    assert_equal 75, record.percent
  end

  test "raises JobStoppedError when stop was requested" do
    @reporter.register(total: 10)
    MissionControl::Jobs::Progress.request_stop(@job.job_id)

    error = assert_raises(MissionControl::Jobs::JobStoppedError) { @reporter.increment }
    assert_match @job.job_id, error.message
  end

  test "check_stopped! is a no-op until stop is requested" do
    assert_nothing_raised { @reporter.check_stopped! }

    MissionControl::Jobs::Progress.request_stop(@job.job_id)
    assert_raises(MissionControl::Jobs::JobStoppedError) { @reporter.check_stopped! }
  end

  test "JobStoppedError is discarded and not retried" do
    job = ProgressJob.new(5, 0)
    MissionControl::Jobs::Progress.request_stop(job.job_id)

    assert_nothing_raised { job.perform_now }
    assert_empty ActiveJob.jobs.failed.to_a
  end

  test "successful perform cleans up the progress row" do
    job = ProgressJob.new(2, 0)
    job.perform_now

    assert_nil MissionControl::Jobs::Progress.find(job.job_id)
  end
end
