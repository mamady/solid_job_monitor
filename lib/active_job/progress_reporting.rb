# Progress reporting mixed into Active Job. Unused methods are inert for jobs
# that never call +progress+.
module ActiveJob::ProgressReporting
  extend ActiveSupport::Concern

  included do
    discard_on MissionControl::Jobs::JobStoppedError

    after_perform { |job| job.send(:complete_mission_control_progress) }
    after_discard { |job, _error| job.send(:complete_mission_control_progress) }
  end

  def progress
    @mission_control_progress_reporter ||= MissionControl::Jobs::Progress::Reporter.new(job_id)
  end

  private
    def complete_mission_control_progress
      @mission_control_progress_reporter&.complete
    end
end
