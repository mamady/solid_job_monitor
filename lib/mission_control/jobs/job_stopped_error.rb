class MissionControl::Jobs::JobStoppedError < StandardError
  def initialize(job_id = nil)
    super(job_id ? "Job #{job_id} was stopped" : "Job was stopped")
  end
end
