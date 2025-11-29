# frozen_string_literal: true

# name: discourse-engagement-activity-report
# about: Adds an admin report combining daily engaged users + poll votes.
# version: 0.0.1
# authors: Jahan Gagan
# url: https://github.com/jahan-ggn/discourse-engagement-activity-report

enabled_site_setting :discourse_engagement_activity_report_enabled

module ::DiscourseEngagementActivityReport
  PLUGIN_NAME = "discourse-engagement-activity-report"
end

require_relative "lib/discourse_engagement_activity_report/engine"

after_initialize do
  next unless SiteSetting.discourse_engagement_activity_report_enabled
  next unless defined?(PollVote)

  Report.add_report("engagement_activity") do |report|
    report.data = []

    start_date = report.start_date.beginning_of_day
    end_date = report.end_date.end_of_day

    engaged = UserAction.count_daily_engaged_users(start_date, end_date)
    poll_votes =
      PollVote
        .joins(poll_option: { poll: { post: :topic } })
        .where.not(topics: { archetype: Archetype.private_message })
        .where(created_at: start_date..end_date)
        .group("DATE(poll_votes.created_at)")
        .count

    all_dates = (engaged.keys + poll_votes.keys).uniq.sort

    all_dates.each do |date|
      e = engaged[date] || 0
      p = poll_votes[date] || 0
      t = e + p

      report.data << {
        x: date,
        engaged_users: e,
        poll_votes: p,
        total: t,
        y: t
      }
    end

    report.total = report.data.sum { |r| r[:total] }

    if report.facets.include?(:prev30Days)
      window_start = report.start_date - 30.days
      window_end = report.start_date

      prev_engaged = UserAction.count_daily_engaged_users(window_start, window_end).values.sum

      prev_polls =
        PollVote
          .joins(poll_option: { poll: { post: :topic } })
          .where.not(topics: { archetype: Archetype.private_message })
          .where(created_at: window_start..window_end)
          .count

      report.prev30Days = prev_engaged + prev_polls
    end

    if report.facets.include?(:prev_period)
      prev_engaged =
        UserAction.count_daily_engaged_users(report.prev_start_date, report.prev_end_date)
                   .values
                   .sum

      prev_polls =
        PollVote
          .joins(poll_option: { poll: { post: :topic } })
          .where.not(topics: { archetype: Archetype.private_message })
          .where(created_at: report.prev_start_date..report.prev_end_date)
          .count

      prev_total = prev_engaged + prev_polls
      days = (report.end_date.to_date - report.start_date.to_date).to_i

      report.prev_period = days > 0 ? prev_total / days : 0
    end
  end
end
