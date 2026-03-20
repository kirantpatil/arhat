# frozen_string_literal: true

module ApplicationHelper
  def time_greeting
    hour = Time.current.hour
    case hour
    when 5..11  then "morning"
    when 12..16 then "afternoon"
    when 17..20 then "evening"
    else             "night"
    end
  end

  def status_badge(status)
    content_tag(:span, status.humanize, class: "badge badge-#{status}")
  end
end
