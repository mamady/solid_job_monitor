class MissionControl::Jobs::Progress::NullStore
  def upsert(**)
    nil
  end

  def find(_job_id)
    nil
  end

  def find_multi(_job_ids)
    {}
  end

  def request_stop(_job_id)
    nil
  end

  def stop_requested?(_job_id)
    false
  end

  def complete(_job_id)
    nil
  end
end
