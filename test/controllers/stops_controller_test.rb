require "test_helper"

class MissionControl::Jobs::StopsControllerTest < ActionDispatch::IntegrationTest
  test "requesting stop for a job" do
    job = DummyJob.perform_later(42)

    post mission_control_jobs.application_job_stop_url(@application, job.job_id)
    assert_redirected_to mission_control_jobs.application_jobs_url(@application, :in_progress)
    follow_redirect!

    assert_select "article.is-success", /Stop requested for job #{job.job_id}/
    assert MissionControl::Jobs::Progress::Store.current.stop_requested?(job.job_id)
  end

  test "stop with invalid ID" do
    post mission_control_jobs.application_job_stop_url(@application, "unknown_id")
    assert_response :redirect
    assert_match /Job with id 'unknown_id' not found/, flash[:alert]
  end
end
