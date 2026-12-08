# frozen_string_literal: true

module DiscourseJournals
  # Finds journal topics by the upstream record id they carry.
  module JournalTopicLookup
    FIELD = "discourse_journals_api_id"

    # Copies of one record are merged into the oldest topic, so the oldest wins
    # while copies still exist.
    def self.live_topic_id(api_id, category_id)
      TopicCustomField
        .joins("INNER JOIN topics ON topics.id = topic_custom_fields.topic_id")
        .where(name: FIELD, value: api_id.to_s)
        .where(topics: { category_id: category_id, deleted_at: nil })
        .order("topics.id ASC")
        .pick(:topic_id)
    end

    # The topic a link to the record should open. When the record's topic was
    # merged into another journal's, its trashed copy still carries the id and
    # its URL permalinks to the topic it was merged into.
    def self.linked_topic(api_id, category_id)
      topic_id = live_topic_id(api_id, category_id)
      return Topic.find_by(id: topic_id) if topic_id

      merged_into(api_id, category_id)
    end

    def self.merged_into(api_id, category_id)
      Topic
        .only_deleted
        .where(category_id: category_id)
        .where(id: TopicCustomField.where(name: FIELD, value: api_id.to_s).select(:topic_id))
        .order(:id)
        .each do |copy|
          target = Permalink.find_by_url(copy.relative_url)&.topic
          return target if target&.category_id == category_id
        end

      nil
    end
    private_class_method :merged_into
  end
end
