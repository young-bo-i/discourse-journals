import { render } from "@ember/test-helpers";
import { module, test } from "qunit";
import { setupRenderingTest } from "discourse/tests/helpers/component-test";
import JournalsUpstreamLink from "discourse/plugins/discourse-journals/discourse/components/journals-upstream-link";

module("Integration | Component | JournalsUpstreamLink", function (hooks) {
  setupRenderingTest(hooks);

  test("shows the absolute journal link with an id placeholder", async function (assert) {
    await render(<template><JournalsUpstreamLink /></template>);

    assert
      .dom(".journals-upstream-link__code")
      .hasText(
        "http://localhost:3000/journal/{id}",
        "the link is absolute and ends in the placeholder"
      );
    assert
      .dom(".journals-upstream-link .copy-button")
      .exists("the link can be copied");
  });
});
