namespace :reminders do
  desc "Send reservation reminders for events happening tomorrow"
  task send: :environment do
    SendReservationRemindersJob.perform_now
  end
end
