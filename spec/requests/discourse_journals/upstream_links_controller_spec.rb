# frozen_string_literal: true

RSpec.describe DiscourseJournals::UpstreamLinksController do
  fab!(:category)

  before do
    enable_current_plugin
    SiteSetting.discourse_journals_category_id = category.id
  end

  def journal_topic(api_id, category: self.category)
    topic = Fabricate(:topic, category: category)
    TopicCustomField.create!(topic: topic, name: "discourse_journals_api_id", value: api_id.to_s)
    topic
  end

  describe "#show" do
    it "sends the visitor to the journal topic carrying the upstream id with a 301" do
      topic = journal_topic(17_756)

      get "/journal/17756"

      expect(response.status).to eq(301)
      expect(response).to redirect_to(topic.relative_url)
    end

    it "picks the oldest topic while copies of one journal still exist" do
      oldest = journal_topic(42)
      journal_topic(42)

      get "/journal/42"

      expect(response).to redirect_to(oldest.relative_url)
    end

    it "follows an id whose topic was merged into another journal to the kept topic" do
      kept = journal_topic(42)
      merged = journal_topic(77)
      DiscourseJournals::DuplicateTopicMerger.merge!(merged.id, kept.id)

      get "/journal/77"

      expect(response.status).to eq(301)
      expect(response).to redirect_to(kept.relative_url)
    end

    it "sends ids without a journal topic to the journal category with a 302" do
      journal_topic(99, category: Fabricate(:category))

      get "/journal/99"

      expect(response.status).to eq(302)
      expect(response).to redirect_to(category.url)
    end

    it "returns 404 when the visitor cannot see the journal category" do
      private_category = Fabricate(:private_category, group: Fabricate(:group))
      SiteSetting.discourse_journals_category_id = private_category.id
      journal_topic(17_756, category: private_category)

      get "/journal/17756"

      expect(response.status).to eq(404)
    end
  end
end
