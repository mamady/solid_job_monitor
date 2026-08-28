require_relative "../application_system_test_case"

class JobProgressTest < ApplicationSystemTestCase
  setup do
    @server = MissionControl::Jobs.applications.flat_map { |app| app.servers.to_a }.find { |server| server.queue_adapter_name == :solid_queue }
    skip "Solid Queue server not available" unless @server
    @application = @server.application

    @worker = SolidQueue::Worker.new(queues: "*", threads: 1, polling_interval: 0.01)

    @server.activating do
      @job = PauseJob.perform_later(20)
    end

    @worker.start
    sleep 0.4

    reporter = MissionControl::Jobs::Progress::Reporter.new(@job.job_id)
    reporter.register(total: 10, message: "Working")
    reporter.update(current: 4)

    visit mission_control_jobs.application_jobs_path(@application, :in_progress, server_id: @server.id)
  end

  teardown do
    @worker&.stop
  end

  test "in-progress list renders a bar with percent" do
    assert_text "40%"
    assert_selector ".job-progress"
  end

  test "stop sets Stopping status" do
    accept_confirm do
      click_on "Stop"
    end

    assert_text /Stop requested/
    visit mission_control_jobs.application_jobs_path(@application, :in_progress, server_id: @server.id)
    assert_text "Stopping"
  end
end
