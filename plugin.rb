# frozen_string_literal: true

# name: discourse-engagement-activity-report
# about: TODO
# meta_topic_id: TODO
# version: 0.0.1
# authors: Discourse
# url: TODO
# required_version: 2.7.0

enabled_site_setting :discourse_engagement_activity_report_enabled

module ::DiscourseEngagementActivityReport
  PLUGIN_NAME = "discourse-engagement-activity-report"
end

require_relative "lib/discourse_engagement_activity_report/engine"

after_initialize do
  # Code which should run after Rails has finished booting
end
