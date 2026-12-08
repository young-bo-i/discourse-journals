# frozen_string_literal: true

module DiscourseJournals
  # The link upstream gives out for a journal: /journal/<upstream record id>.
  # A synced journal opens its topic. Any other id lands on the journal
  # category, with a temporary redirect because a later sync may add the topic.
  class UpstreamLinksController < ::ApplicationController
    requires_plugin DiscourseJournals::PLUGIN_NAME

    skip_before_action :check_xhr, :preload_json

    def show
      category = Category.find_by(id: SiteSetting.discourse_journals_category_id.to_i)
      raise Discourse::NotFound if category.nil? || !guardian.can_see?(category)

      topic = JournalTopicLookup.linked_topic(params[:api_id].to_i, category.id)
      if topic && guardian.can_see?(topic)
        redirect_to topic.relative_url, status: :moved_permanently
      else
        redirect_to category.url, status: :found
      end
    end
  end
end
