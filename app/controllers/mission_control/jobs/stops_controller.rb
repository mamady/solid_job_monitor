class MissionControl::Jobs::StopsController < MissionControl::Jobs::ApplicationController
  include MissionControl::Jobs::JobScoped

  def create
    unless MissionControl::Jobs::Progress.available?
      redirect_to redirect_location, alert: "Progress tracking is not installed. Run rails db:migrate to enable cooperative stop."
      return
    end

    MissionControl::Jobs::Progress.request_stop(@job.job_id)
    redirect_to redirect_location, notice: "Stop requested for job #{@job.job_id}. It will stop the next time it reports progress or calls check_stopped!."
  end

  private
    def jobs_relation
      ActiveJob.jobs
    end

    def redirect_location
      application_jobs_url(@application, :in_progress, **jobs_filter_param)
    end
end
