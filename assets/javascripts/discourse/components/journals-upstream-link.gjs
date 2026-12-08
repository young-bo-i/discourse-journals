import { getAbsoluteURL } from "discourse/lib/get-url";
import DCopyButton from "discourse/ui-kit/d-copy-button";
import { i18n } from "discourse-i18n";

// Must match the /journal/:api_id route in plugin.rb.
const LINK_PATH = "/journal/";

function linkTemplate() {
  return `${getAbsoluteURL(LINK_PATH)}{id}`;
}

const JournalsUpstreamLink = <template>
  <section class="journals-section journals-upstream-link">
    <div class="section-header">
      <h3>{{i18n "discourse_journals.admin.upstream_link.heading"}}</h3>
    </div>

    <div class="section-content">
      <p class="journals-upstream-link__desc">{{i18n
          "discourse_journals.admin.upstream_link.description"
        }}</p>

      {{#let (linkTemplate) as |url|}}
        <div class="journals-upstream-link__url">
          <code class="journals-upstream-link__code">{{url}}</code>
          <DCopyButton
            @translatedLabel={{i18n
              "discourse_journals.admin.upstream_link.copy"
            }}
            @translatedLabelAfterCopy={{i18n
              "discourse_journals.admin.upstream_link.copied"
            }}
            @value={{url}}
          />
        </div>
      {{/let}}

      <ul class="journals-upstream-link__rules">
        <li>{{i18n "discourse_journals.admin.upstream_link.found"}}</li>
        <li>{{i18n "discourse_journals.admin.upstream_link.not_found"}}</li>
      </ul>
    </div>
  </section>
</template>;

export default JournalsUpstreamLink;
