require "test_helper"

class MissionControl::Jobs::ProgressesControllerTest < ActionDispatch::IntegrationTest
  test "show progress as json" do
    job = DummyJob.perform_later(42)
    DummyJob.new.tap { |instance|
      instance.job_id = job.job_id
      instance.progress.register(total: 10)
      instance.progress.update(current: 4)
    }

    get mission_control_jobs.application_job_progress_url(@application, job.job_id), as: :json
    assert_response :ok

    payload = JSON.parse(response.body)
    assert_equal job.job_id, payload["job_id"]
    assert_equal 4, payload["current"]
    assert_equal 10, payload["total"]
    assert_equal 40, payload["percent"]
    assert_equal false, payload["stop_requested"]
    assert_equal false, payload["missing"]
  end

  test "show progress as json when missing" do
    job = DummyJob.perform_later(42)

    get mission_control_jobs.application_job_progress_url(@application, job.job_id), as: :json
    assert_response :ok

    payload = JSON.parse(response.body)
    assert_equal true, payload["missing"]
  end

  test "in-progress index shows a progress bar with percent" do
    job = PauseJob.perform_later(5)
    perform_enqueued_jobs_async do
      DummyJob.new.tap { |instance|
        instance.job_id = job.job_id
        instance.progress.register(total: 10)
        instance.progress.update(current: 4)
      }

      get mission_control_jobs.application_jobs_url(@application, :in_progress)
      assert_response :ok
      assert_select ".job-progress-label", text: "40%"
      assert_select "th", text: "Progress"
    end
  end

  test "in-progress index shows an em dash when the job has not registered" do
    PauseJob.perform_later(5)
    perform_enqueued_jobs_async do
      get mission_control_jobs.application_jobs_url(@application, :in_progress)
      assert_response :ok
      assert_select "tr.job", text: /—/
    end
  end

  test "job details show progress and a stop button" do
    job = PauseJob.perform_later(5)
    perform_enqueued_jobs_async do
      DummyJob.new.tap { |instance|
        instance.job_id = job.job_id
        instance.progress.register(total: 5)
        instance.progress.update(current: 1)
      }

      get mission_control_jobs.application_job_url(@application, job.job_id)
      assert_response :ok
      assert_select ".job-progress-label", text: "20%"
      assert_select "form", /Stop/
    end
  end
end
