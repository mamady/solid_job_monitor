class MissionControl::Jobs::JobsController < MissionControl::Jobs::ApplicationController
  include MissionControl::Jobs::JobScoped

  skip_before_action :set_job, only: :index

  def index
    @job_class_names = jobs_with_status.job_class_names
    @queue_names = ActiveJob.queues.map(&:name)

    @jobs_page = MissionControl::Jobs::Page.new(filtered_jobs_with_status, page: params[:page].to_i)
    @jobs_count = @jobs_page.total_count
    load_progress_for_page
  end

  def show
    load_progress_for_job
  end

  private
    def jobs_relation
      filtered_jobs
    end

    def filtered_jobs_with_status
      filtered_jobs.with_status(jobs_status)
    end

    def jobs_with_status
      ActiveJob.jobs.with_status(jobs_status)
    end

    def filtered_jobs
      ActiveJob.jobs.where(**@job_filters)
    end

    helper_method :jobs_status

    def jobs_status
      params[:status].presence&.inquiry
    end

    def load_progress_for_page
      return unless jobs_status&.in_progress? && MissionControl::Jobs::Progress.available?

      job_ids = @jobs_page.records.map(&:job_id)
      @progress_by_job_id = MissionControl::Jobs::Progress.find_multi(job_ids)
    end

    def load_progress_for_job
      return unless MissionControl::Jobs::Progress.available?

      @progress = MissionControl::Jobs::Progress.find(@job.job_id)
    end
end
