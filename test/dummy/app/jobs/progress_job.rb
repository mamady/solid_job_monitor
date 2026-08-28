class ProgressJob < ApplicationJob
  def perform(steps = 5, pause = 0)
    progress.register(total: steps, message: "Working")
    steps.times do
      sleep(pause) if pause.to_f > 0
      progress.increment
    end
  end
end
