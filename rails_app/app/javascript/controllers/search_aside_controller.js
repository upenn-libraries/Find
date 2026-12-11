import { Controller } from "@hotwired/stimulus";

// Shows the number of results in the search aside's heading once its turbo frame has loaded. The frame's content
// carries the number in data-search-aside-total. If the frame fails to load, the placeholder is hidden.
export default class extends Controller {
  static targets = ["count"];

  loaded() {
    const total = this.element.querySelector("[data-search-aside-total]")?.dataset.searchAsideTotal;
    if (total === undefined) {
      this.failed();
      return;
    }
    this.countTarget.textContent = total;
  }

  failed() {
    this.countTarget.hidden = true;
  }
}
