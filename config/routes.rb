# frozen_string_literal: true

DiscourseEngagementActivityReport::Engine.routes.draw do
  get "/examples" => "examples#index"
  # define routes here
end

Discourse::Application.routes.draw { mount ::DiscourseEngagementActivityReport::Engine, at: "discourse-engagement-activity-report" }
