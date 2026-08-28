class MissionControl::Jobs::Progress::Store
  class << self
    def current
      @current ||= available? ? new : null_store
    end

    def available?
      return @available unless @available.nil?

      @available = MissionControl::Jobs::JobProgress.table_exists?
    rescue ActiveRecord::ActiveRecordError
      @available = false
    end

    def reset!
      @current = nil
      @available = nil
    end

    private
      def null_store
        warn_if_missing
        MissionControl::Jobs::Progress::NullStore.new
      end

      def warn_if_missing
        return if @warned

        @warned = true
        logger = (defined?(Rails) && Rails.respond_to?(:logger) && Rails.logger) || MissionControl::Jobs.logger
        logger&.warn(
          "[solid_job_monitor] mission_control_job_progresses table is missing. " \
            "Run rails db:migrate to enable job progress and cooperative stop."
        )
      end
  end

  def upsert(job_id:, current: 0, total: nil, percent: nil, message: nil)
    record = MissionControl::Jobs::JobProgress.find_or_initialize_by(job_id: job_id)
    record.current = current
    record.total = total unless total.nil?
    record.percent = percent unless percent.nil?
    record.message = message unless message.nil?
    record.save!
    record
  end

  def find(job_id)
    MissionControl::Jobs::JobProgress.find_by(job_id: job_id)
  end

  def find_multi(job_ids)
    return {} if job_ids.blank?

    MissionControl::Jobs::JobProgress.where(job_id: job_ids).index_by(&:job_id)
  end

  def request_stop(job_id)
    record = MissionControl::Jobs::JobProgress.find_or_initialize_by(job_id: job_id)
    record.stop_requested = true
    record.save!
    record
  end

  def stop_requested?(job_id)
    MissionControl::Jobs::JobProgress.where(job_id: job_id, stop_requested: true).exists?
  end

  def complete(job_id)
    MissionControl::Jobs::JobProgress.where(job_id: job_id).delete_all
  end
end
