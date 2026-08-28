module MissionControl::Jobs::Progress
  def self.available?
    Store.available?
  end

  def self.find(job_id)
    Store.current.find(job_id)
  end

  def self.find_multi(job_ids)
    Store.current.find_multi(job_ids)
  end

  def self.request_stop(job_id)
    Store.current.request_stop(job_id)
  end
end
