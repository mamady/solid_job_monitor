module MissionControl
  module Jobs
    class JobProgress < ApplicationRecord
      self.table_name = "mission_control_job_progresses"
    end
  end
end
