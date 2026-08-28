class MissionControl::Jobs::Progress::Reporter
  def initialize(job_id)
    @job_id = job_id
    @current = 0
    @total = nil
  end

  def register(total:, message: nil)
    check_stopped!
    @total = total
    @current = 0
    persist(percent: computed_percent(0), message: message)
  end

  def update(current: nil, total: nil, percent: nil, message: nil)
    check_stopped!
    @current = current unless current.nil?
    @total = total unless total.nil?
    persist(percent: computed_percent(percent), message: message)
  end

  def increment(by: 1)
    check_stopped!
    @current = @current.to_i + by
    persist(percent: computed_percent(nil))
  end

  def check_stopped!
    raise MissionControl::Jobs::JobStoppedError.new(@job_id) if store.stop_requested?(@job_id)
  end

  def complete
    store.complete(@job_id)
  end

  private
    def persist(percent:, message: nil)
      store.upsert(
        job_id: @job_id,
        current: @current.to_i,
        total: @total,
        percent: percent,
        message: message
      )
    end

    def computed_percent(explicit)
      return clamp_percent(explicit) unless explicit.nil?
      return nil if @total.nil? || @total.to_i <= 0

      clamp_percent(((@current.to_f / @total) * 100).round)
    end

    def clamp_percent(value)
      return nil if value.nil?

      value.to_i.clamp(0, 100)
    end

    def store
      MissionControl::Jobs::Progress::Store.current
    end
end
