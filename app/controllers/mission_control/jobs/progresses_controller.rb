class MissionControl::Jobs::ProgressesController < MissionControl::Jobs::ApplicationController
  def show
    progress = MissionControl::Jobs::Progress.find(params[:job_id]) if MissionControl::Jobs::Progress.available?

    respond_to do |format|
      format.json { render json: progress_payload(progress) }
      format.html { render partial: "mission_control/jobs/jobs/progress_bar", locals: { progress: progress, job_id: params[:job_id] } }
    end
  end

  private
    def progress_payload(progress)
      if progress
        {
          job_id: progress.job_id,
          current: progress.current,
          total: progress.total,
          percent: progress.percent,
          message: progress.message,
          stop_requested: progress.stop_requested,
          missing: false
        }
      else
        { job_id: params[:job_id], missing: true }
      end
    end
end
